import 'dart:async';
import 'dart:convert' show jsonDecode;

import 'package:demandium_provider/common/enums/enums.dart';
import 'package:demandium_provider/helper/data_sync_helper.dart';
import 'package:demandium_provider/helper/error_logger.dart';
import 'package:get/get.dart';
import 'package:demandium_provider/util/core_export.dart';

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
        if (_offset < _pageSize!) {
          getProviderReview(offset + 1, isLoading: true);
        }
      }
    });
  }

  Future<void> getProviderReview(int offset, {bool isLoading = false}) async {
    _offset = offset;
    if (isLoading) {
      _isLoading = true;
      update();
    }
    Response response = await reviewRepo.getProviderReviewList(offset);
    if (response.statusCode == 200 && response.body['response_code'] == 'default_200') {
      _pageSize = response.body['content']['reviews']['last_page'];
      if (offset == 1) {
        _providerReviewList = [];
        _providerRating = null;
      }
      response.body['content']['reviews']['data'].forEach((review) {
        _providerReviewList!.add(Review.fromJson(review));
      });
      _providerRating = Rating.fromJson(response.body['content']['rating']);
    } else {
      _providerReviewList = [];
      _providerRating = null;
    }
    _isLoading = false;
    update();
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
        if (_applyServiceReviewBody(localResponse.response!.body)) {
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
        if (_applyServiceReviewBody(clientResponse.response!.body)) {
          _loadedServiceReviewId = serviceId;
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
      if (clientResponse.isSuccess && clientResponse.response?.statusCode == 200) {
        _applyServiceReviewBody(clientResponse.response!.body);
        _loadedServiceReviewId = serviceId;
      }
    } catch (error, stack) {
      ErrorLogger.record(error, stack, reason: 'refreshServiceReviewFromNetwork');
    } finally {
      _isLoadingServiceReviews = false;
      update();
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
