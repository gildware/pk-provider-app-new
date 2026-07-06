import 'dart:async';
import 'dart:convert' show jsonDecode;

import 'package:demandium_provider/common/enums/enums.dart';
import 'package:demandium_provider/common/model/api_response_model.dart';
import 'package:demandium_provider/feature/service_details/model/service_faq_model.dart';
import 'package:demandium_provider/feature/service_details/model/variant_model.dart';
import 'package:demandium_provider/helper/data_sync_helper.dart';
import 'package:demandium_provider/helper/error_logger.dart';
import 'package:get/get.dart';
import 'package:demandium_provider/util/core_export.dart';

enum ServiceTabControllerState { serviceOverview, priceTable, faq, review }

class ServiceDetailsController extends GetxController with GetSingleTickerProviderStateMixin implements GetxService {
  final ServiceDetailsRepo serviceDetailsRepo;
  ServiceDetailsController({required this.serviceDetailsRepo});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _loadedServiceId;
  bool _faqLoaded = false;
  bool _isLoadingFaq = false;
  bool get isLoadingFaq => _isLoadingFaq;

  List<VariantModel> _variantList = [];
  List<VariantModel> get variantList => _variantList;

  ServiceDetailsModel? serviceDetailsModel;
  ServiceFaqModel? serviceFaqModel;

  final List<Widget> myTabs = [
    Tab(text: 'overview'.tr),
    Tab(text: 'price_table'.tr),
    Tab(text: 'FAQs'.tr),
    Tab(text: 'review'.tr),
  ];

  TabController? controller;
  var servicePageCurrentState = ServiceTabControllerState.serviceOverview;

  bool hasServicePreviewFor(String serviceId) {
    return _loadedServiceId == serviceId && serviceDetailsModel?.content?.id != null;
  }

  bool shouldShowServiceShimmer(String serviceId) {
    return _isLoading && !hasServicePreviewFor(serviceId);
  }

  void seedServicePreview(String serviceId, ServiceModel preview) {
    if (serviceId.isEmpty || preview.id != serviceId) {
      return;
    }

    _loadedServiceId = serviceId;
    serviceDetailsModel = ServiceDetailsModel(content: preview);
    _variantList = _parseVariants(preview);
    _isLoading = false;
    update();
  }

  Future<void> prefetchServiceDetails(String serviceId) async {
    if (serviceId.isEmpty) {
      return;
    }
    unawaited(serviceDetailsRepo.getServiceDetailsDataCached(
      serviceId: serviceId,
      source: DataSourceEnum.client,
    ));
  }

  Future<void> getServiceDetailsData(String serviceId) async {
    if (serviceId.isEmpty) {
      return;
    }

    final bool serviceChanged = _loadedServiceId != null && _loadedServiceId != serviceId;
    final bool hasPreview = hasServicePreviewFor(serviceId) && !serviceChanged;
    if (serviceChanged) {
      serviceDetailsModel = null;
      serviceFaqModel = null;
      _variantList = [];
      _faqLoaded = false;
      _loadedServiceId = null;
    }

    _isLoading = !hasPreview;
    update();

    try {
      var applied = false;
      await DataSyncHelper.fetchAndSyncData(
        fetchFromLocal: () => serviceDetailsRepo.getServiceDetailsDataCached(
          serviceId: serviceId,
          source: DataSourceEnum.local,
        ),
        fetchFromClient: () => serviceDetailsRepo.getServiceDetailsDataCached(
          serviceId: serviceId,
          source: DataSourceEnum.client,
        ),
        onResponse: (body, source) {
          if (_applyServiceDetailsBody(body)) {
            applied = true;
          }
        },
        suppressErrorWhenLocalSucceeded: true,
        backgroundClientRefresh: true,
      );

      if (applied) {
        return;
      }

      final clientResponse = await serviceDetailsRepo.getServiceDetailsDataCached(
        serviceId: serviceId,
        source: DataSourceEnum.client,
      );
      if (clientResponse.isSuccess && clientResponse.response?.statusCode == 200) {
        _applyServiceDetailsBody(clientResponse.response?.body);
      }
    } catch (error, stack) {
      ErrorLogger.record(error, stack, reason: 'getServiceDetailsData');
    } finally {
      _isLoading = false;
      update();
    }
  }

  bool _applyServiceDetailsBody(dynamic body) {
    if (body is! Map || body['response_code'] != 'default_200') {
      return false;
    }

    serviceDetailsModel = ServiceDetailsModel.fromJson(Map<String, dynamic>.from(body));
    final content = serviceDetailsModel?.content;
    if (content == null) {
      return false;
    }

    _loadedServiceId = content.id;
    _variantList = _parseVariants(content);
    return true;
  }

  List<VariantModel> _parseVariants(ServiceModel content) {
    final variants = <VariantModel>[];
    final reactFormats = content.variationsReactFormat;
    if (reactFormats != null && reactFormats.isNotEmpty) {
      for (final element in reactFormats) {
        if (element.variationName == null || element.variationPrice == null) {
          continue;
        }
        variants.add(VariantModel(
          variantName: element.variationName!,
          price: element.variationPrice!,
          description: element.description,
          imageFullPath: element.imageFullPath ?? element.image,
        ));
      }
    } else if (content.variations != null) {
      for (final element in content.variations!) {
        if (element.variant == null || element.price == null) {
          continue;
        }
        variants.add(VariantModel(
          variantName: element.variant!,
          price: element.price!,
        ));
      }
    }
    variants.sort((a, b) => a.price.compareTo(b.price));
    return variants;
  }

  Future<void> loadServiceFaqIfNeeded(String serviceId) async {
    if (serviceId.isEmpty || _faqLoaded) {
      if (_faqLoaded) {
        unawaited(_refreshServiceFaqInBackground(serviceId));
      }
      return;
    }

    var appliedFromCache = false;
    try {
      final localResponse = await serviceDetailsRepo.getServiceFAQDataCached(
        serviceId: serviceId,
        source: DataSourceEnum.local,
      );
      if (localResponse.isSuccess && localResponse.response?.body != null) {
        if (_applyServiceFaqBody(localResponse.response!.body)) {
          appliedFromCache = true;
          _faqLoaded = true;
          update();
          unawaited(_refreshServiceFaqInBackground(serviceId));
        }
      }
    } catch (error, stack) {
      ErrorLogger.record(error, stack, reason: 'loadServiceFaqIfNeeded local');
    }

    if (appliedFromCache) {
      return;
    }

    _isLoadingFaq = true;
    update();
    await _refreshServiceFaqFromNetwork(serviceId);
  }

  Future<void> _refreshServiceFaqInBackground(String serviceId) async {
    try {
      final clientResponse = await serviceDetailsRepo.getServiceFAQDataCached(
        serviceId: serviceId,
        source: DataSourceEnum.client,
      );
      if (clientResponse.isSuccess && clientResponse.response?.statusCode == 200) {
        if (_applyServiceFaqBody(clientResponse.response!.body)) {
          _faqLoaded = true;
          update();
        }
      }
    } catch (error, stack) {
      ErrorLogger.record(error, stack, reason: 'refreshServiceFaqInBackground');
    }
  }

  Future<void> _refreshServiceFaqFromNetwork(String serviceId) async {
    try {
      final clientResponse = await serviceDetailsRepo.getServiceFAQDataCached(
        serviceId: serviceId,
        source: DataSourceEnum.client,
      );
      if (clientResponse.isSuccess && clientResponse.response?.statusCode == 200) {
        _applyServiceFaqBody(clientResponse.response!.body);
        _faqLoaded = true;
      }
    } catch (error, stack) {
      ErrorLogger.record(error, stack, reason: 'refreshServiceFaqFromNetwork');
    } finally {
      _isLoadingFaq = false;
      update();
    }
  }

  bool _applyServiceFaqBody(dynamic body) {
    if (body is! Map || body['response_code'] != 'default_200') {
      return false;
    }
    serviceFaqModel = ServiceFaqModel.fromJson(Map<String, dynamic>.from(body));
    return true;
  }

  void onTabSelected(int index, String serviceId) {
    switch (index) {
      case 0:
        updateServicePageCurrentState(ServiceTabControllerState.serviceOverview);
        break;
      case 1:
        updateServicePageCurrentState(ServiceTabControllerState.priceTable);
        break;
      case 2:
        updateServicePageCurrentState(ServiceTabControllerState.faq);
        loadServiceFaqIfNeeded(serviceId);
        break;
      case 3:
        updateServicePageCurrentState(ServiceTabControllerState.review);
        if (Get.isRegistered<ReviewController>()) {
          Get.find<ReviewController>().loadServiceReviewIfNeeded(serviceId);
        }
        break;
    }
  }

  void updateServicePageCurrentState(ServiceTabControllerState serviceDetailsTabControllerState, {bool shouldUpdate = true}) {
    servicePageCurrentState = serviceDetailsTabControllerState;
    if (shouldUpdate) {
      update();
    } else {
      controller?.index = 0;
    }
  }

  @override
  void onInit() {
    super.onInit();
    controller = TabController(vsync: this, length: myTabs.length);
  }
}
