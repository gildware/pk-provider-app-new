import 'dart:async';
import 'dart:convert' show jsonDecode;

import 'package:panun_kaergar_provider/common/enums/enums.dart';
import 'package:panun_kaergar_provider/helper/data_sync_helper.dart';
import 'package:panun_kaergar_provider/helper/error_logger.dart';
import 'package:panun_kaergar_provider/helper/silent_api_context.dart';
import 'package:get/get.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';

class ReviewController extends GetxController implements GetxService {
  final ReviewRepo reviewRepo;
  ReviewController({required this.reviewRepo});

  int? _pageSize;
  int _offset = 1;

  int get offset => _offset;
  int? get pageSize => _pageSize;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isLoadingServiceReviews = false;
  bool get isLoadingServiceReviews => _isLoadingServiceReviews;

  String? _loadedServiceReviewId;
  String? _loadingServiceReviewId;

  List<Review>? _providerReviewList;
  List<Review>? get providerReviewList => _providerReviewList;

  Rating? _providerRating;
  Rating? get providerRating => _providerRating;

  List<Review>? _serviceReviewList = [];
  List<Review>? get serviceReviewList => _serviceReviewList!;

  Rating? _serviceRating;
  Rating? get serviceRating => _serviceRating;

  final ScrollController scrollController = ScrollController();

  @override
  void onInit() {
    super.onInit();
    scrollController.addListener(() {
      if (scrollController.position.maxScrollExtent == scrollController.position.pixels) {
        if (_pageSize != null && _offset < _pageSize!) {
          getProviderReview(offset + 1, isLoading: true);
        }
      }
    });
  }

  Future<void> getProviderReview(
    int offset, {
    bool isLoading = false,
    bool forceRefresh = false,
  }) async {
    _offset = offset;
    if (offset == 1) {
      if (forceRefresh) {
        await reviewRepo.clearProviderReviewCache();
        _providerReviewList = null;
        _providerRating = null;
      }
      update();
      await _loadProviderReviewFirstPage(
        isLoading: isLoading,
        forceRefresh: forceRefresh,
      );
      return;
    }

    if (isLoading) {
      _isLoading = true;
      update();
    }
    final response = await reviewRepo.getProviderReviewList(offset);
    _applyProviderReviewResponse(response, offset);
    _isLoading = false;
    update();
  }

  Future<void> _loadProviderReviewFirstPage({
    bool isLoading = false,
    bool forceRefresh = false,
  }) async {
    if (isLoading || forceRefresh || _providerReviewList == null) {
      _isLoading = true;
      update();
    }

    if (!forceRefresh) {
      var appliedFromCache = false;
      try {
        final localResponse = await reviewRepo.getProviderReviewListCached(
          offset: 1,
          source: DataSourceEnum.local,
        );
        if (localResponse.isSuccess && localResponse.response?.body != null) {
          if (_applyProviderReviewBody(localResponse.response!.body, offset: 1) &&
              (_providerReviewList?.isNotEmpty ?? false)) {
            appliedFromCache = true;
            update();
            unawaited(_refreshProviderReviewInBackground());
          }
        }
      } catch (error, stack) {
        ErrorLogger.record(error, stack, reason: 'getProviderReview local');
      }

      if (appliedFromCache) {
        _isLoading = false;
        update();
        return;
      }
    }

    await _refreshProviderReviewFromNetwork(isLoading: isLoading || forceRefresh);
  }

  Future<void> _refreshProviderReviewInBackground() async {
    try {
      await SilentApiContext.run(() async {
        final clientResponse = await reviewRepo.getProviderReviewListCached(
          offset: 1,
          source: DataSourceEnum.client,
        );
        if (clientResponse.isSuccess &&
            clientResponse.response?.statusCode == 200 &&
            clientResponse.response?.body != null) {
          if (_applyProviderReviewBody(clientResponse.response!.body, offset: 1)) {
            update();
          }
        }
      });
    } catch (error, stack) {
      ErrorLogger.record(error, stack, reason: 'refreshProviderReviewInBackground');
    }
  }

  Future<void> _refreshProviderReviewFromNetwork({bool isLoading = false}) async {
    final hadExistingData = _providerReviewList != null && _providerReviewList!.isNotEmpty;
    try {
      final clientResponse = await reviewRepo.getProviderReviewListCached(
        offset: 1,
        source: DataSourceEnum.client,
      );
      if (clientResponse.isSuccess &&
          clientResponse.response?.statusCode == 200 &&
          clientResponse.response?.body != null) {
        if (!_applyProviderReviewBody(clientResponse.response!.body, offset: 1) &&
            !hadExistingData) {
          _setEmptyProviderReviewsUnlessProfileHasRatings();
        }
      } else if (!hadExistingData) {
        _setEmptyProviderReviewsUnlessProfileHasRatings();
      }
    } catch (error, stack) {
      ErrorLogger.record(error, stack, reason: 'refreshProviderReviewFromNetwork');
      if (!hadExistingData) {
        _setEmptyProviderReviewsUnlessProfileHasRatings();
      }
    } finally {
      _isLoading = false;
      _providerReviewList ??= [];
      update();
    }
  }

  void _applyProviderReviewResponse(Response response, int offset) {
    if (response.statusCode == 200 && response.body['response_code'] == 'default_200') {
      _applyProviderReviewBody(response.body, offset: offset);
    } else if (offset == 1 && (_providerReviewList == null || _providerReviewList!.isEmpty)) {
      _setEmptyProviderReviewsUnlessProfileHasRatings();
    }
  }

  void _setEmptyProviderReviewsUnlessProfileHasRatings() {
    _providerReviewList = [];
    if (!_applyProfileRatingFallback()) {
      _providerRating = Rating(ratingCount: 0, averageRating: 0, ratingGroupCount: []);
    }
  }

  bool _applyProfileRatingFallback({bool onlyIfUnset = false}) {
    if (!Get.isRegistered<UserProfileController>()) {
      return false;
    }

    final providerInfo =
        Get.find<UserProfileController>().providerModel?.content?.providerInfo;
    if (providerInfo == null ||
        (providerInfo.ratingCount ?? 0) <= 0 ||
        providerInfo.avgRating == null) {
      return false;
    }

    if (onlyIfUnset && _providerRating != null) {
      return true;
    }

    _providerRating = Rating(
      ratingCount: providerInfo.ratingCount,
      averageRating: providerInfo.avgRating,
      ratingGroupCount: _providerRating?.ratingGroupCount ?? [],
    );
    return true;
  }

  bool _applyProviderReviewBody(dynamic body, {required int offset}) {
    if (body is! Map || body['response_code'] != 'default_200') {
      return false;
    }

    final reviewsContent = body['content']?['reviews'];
    final reviewData = reviewsContent?['data'];
    if (reviewsContent is! Map || reviewData is! List) {
      return false;
    }

    final parsedReviews = <Review>[];
    for (final review in reviewData) {
      if (review is! Map) {
        continue;
      }
      try {
        parsedReviews.add(Review.fromJson(Map<String, dynamic>.from(review)));
      } catch (error, stack) {
        ErrorLogger.record(error, stack, reason: 'parseProviderReviewItem');
      }
    }

    var applied = false;

    try {
      _providerRating = Rating.fromJson(Map<String, dynamic>.from(body['content']['rating']));
      applied = true;
    } catch (error, stack) {
      ErrorLogger.record(error, stack, reason: 'parseProviderReviewRating');
    }

    final lastPage = reviewsContent['last_page'];
    if (lastPage != null) {
      _pageSize = int.tryParse(lastPage.toString());
    }

    if (offset == 1) {
      _providerReviewList = parsedReviews;
    } else {
      _providerReviewList ??= [];
      _providerReviewList!.addAll(parsedReviews);
    }

    return applied || parsedReviews.isNotEmpty;
  }

  bool isServiceReviewsLoadedFor(String serviceId) {
    return _loadedServiceReviewId == serviceId && _serviceReviewList != null;
  }

  Future<void> loadServiceReviewIfNeeded(String serviceId) async {
    if (serviceId.isEmpty) {
      return;
    }
    if (isServiceReviewsLoadedFor(serviceId)) {
      unawaited(_refreshServiceReviewInBackground(serviceId));
      return;
    }

    _loadedServiceReviewId = null;
    _loadingServiceReviewId = serviceId;
    _serviceReviewList = [];
    _serviceRating = null;
    _isLoadingServiceReviews = true;
    update();

    var appliedFromCache = false;
    try {
      final localResponse = await reviewRepo.getServiceReviewListCached(
        serviceId: serviceId,
        offset: 1,
        source: DataSourceEnum.local,
      );
      if (localResponse.isSuccess && localResponse.response?.body != null) {
        if (_loadingServiceReviewId == serviceId && _applyServiceReviewBody(localResponse.response!.body)) {
          appliedFromCache = true;
          _loadedServiceReviewId = serviceId;
          update();
          unawaited(_refreshServiceReviewInBackground(serviceId));
        }
      }
    } catch (error, stack) {
      ErrorLogger.record(error, stack, reason: 'loadServiceReviewIfNeeded local');
    }

    if (appliedFromCache) {
      if (_loadingServiceReviewId == serviceId) {
        _loadingServiceReviewId = null;
      }
      _isLoadingServiceReviews = false;
      update();
      return;
    }

    await _refreshServiceReviewFromNetwork(serviceId);
  }

  Future<void> getServiceReview(String serviceID) async {
    await loadServiceReviewIfNeeded(serviceID);
  }

  Future<void> _refreshServiceReviewInBackground(String serviceId) async {
    try {
      final clientResponse = await reviewRepo.getServiceReviewListCached(
        serviceId: serviceId,
        offset: 1,
        source: DataSourceEnum.client,
      );
      if (clientResponse.isSuccess && clientResponse.response?.statusCode == 200) {
        if (_loadedServiceReviewId != serviceId) {
          return;
        }
        if (_applyServiceReviewBody(clientResponse.response!.body)) {
          update();
        }
      }
    } catch (error, stack) {
      ErrorLogger.record(error, stack, reason: 'refreshServiceReviewInBackground');
    }
  }

  Future<void> _refreshServiceReviewFromNetwork(String serviceId) async {
    try {
      final clientResponse = await reviewRepo.getServiceReviewListCached(
        serviceId: serviceId,
        offset: 1,
        source: DataSourceEnum.client,
      );
      if (_loadingServiceReviewId != serviceId) {
        return;
      }
      if (clientResponse.isSuccess && clientResponse.response?.statusCode == 200) {
        _applyServiceReviewBody(clientResponse.response!.body);
        _loadedServiceReviewId = serviceId;
      }
    } catch (error, stack) {
      ErrorLogger.record(error, stack, reason: 'refreshServiceReviewFromNetwork');
    } finally {
      if (_loadingServiceReviewId == serviceId) {
        _loadingServiceReviewId = null;
        _isLoadingServiceReviews = false;
        update();
      }
    }
  }

  bool _applyServiceReviewBody(dynamic body) {
    if (body is! Map || body['response_code'] != 'default_200') {
      return false;
    }

    _serviceReviewList = [];
    try {
      body['content']['reviews']['data'].forEach((review) {
        _serviceReviewList!.add(Review.fromJson(review));
      });
    } catch (error) {
      if (kDebugMode) {
        print('error : $error');
      }
    }
    try {
      _serviceRating = Rating.fromJson(body['content']['rating']);
    } catch (error) {
      if (kDebugMode) {
        print('rating get error : $error');
      }
    }
    return true;
  }

  Future<ResponseModel> replyReview({
    required String reviewId,
    required String reviewContent,
    String? fromPage,
    String? serviceId,
  }) async {
    _isLoading = true;
    update();
    Response response = await reviewRepo.replyReview(reviewId: reviewId, reviewContent: reviewContent);
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      if (fromPage == 'service' && serviceId != null) {
        _loadedServiceReviewId = null;
        await loadServiceReviewIfNeeded(serviceId);
      } else {
        await getProviderReview(1);
      }
      responseModel = ResponseModel(true, 'success');
    } else {
      responseModel = ResponseModel(false, response.body['message'] ?? 'failed');
    }
    _isLoading = false;
    update();

    return responseModel;
  }
}
