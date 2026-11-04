import 'dart:async';
import 'dart:convert' show jsonDecode;

import 'package:panun_kaergar_provider/common/model/api_response_model.dart';
import 'package:panun_kaergar_provider/feature/service_details/model/service_faq_model.dart';
import 'package:panun_kaergar_provider/feature/service_details/model/variant_model.dart';
import 'package:panun_kaergar_provider/helper/data_sync_helper.dart';
import 'package:panun_kaergar_provider/helper/error_logger.dart';
import 'package:get/get.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';

class ServiceDetailsController extends GetxController implements GetxService {
  final ServiceDetailsRepo serviceDetailsRepo;
  ServiceDetailsController({required this.serviceDetailsRepo});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _loadedServiceId;
  bool _faqLoaded = false;
  bool _isLoadingFaq = false;
  bool _faqAvailabilityResolved = false;
  bool get isLoadingFaq => _isLoadingFaq;
  bool get faqAvailabilityResolved => _faqAvailabilityResolved;

  bool get hasFaqs {
    final faqs = serviceFaqModel?.content?.data;
    return faqs != null && faqs.isNotEmpty;
  }

  List<VariantModel> _variantList = [];
  List<VariantModel> get variantList => _variantList;

  ServiceDetailsModel? serviceDetailsModel;
  ServiceFaqModel? serviceFaqModel;

  bool hasServicePreviewFor(String serviceId) {
    return _loadedServiceId == serviceId && serviceDetailsModel?.content?.id != null;
  }

  bool shouldShowServiceShimmer(String serviceId) {
    return _isLoading && !hasServicePreviewFor(serviceId);
  }

  /// Structured overview from the detail API. List/seed payloads almost never include this.
  bool hasStructuredOverview(ServiceModel? service) => service?.overviewContent != null;

  bool shouldShowOverviewSkeleton(String serviceId) {
    return hasServicePreviewFor(serviceId) &&
        _isLoading &&
        !hasStructuredOverview(serviceDetailsModel?.content);
  }

  void seedServicePreview(String serviceId, ServiceModel preview) {
    if (serviceId.isEmpty || preview.id != serviceId) {
      return;
    }

    _loadedServiceId = serviceId;
    serviceDetailsModel = ServiceDetailsModel(content: preview);
    _variantList = _parseVariants(preview);
    // Keep loading until detail API delivers overview_content (seed is never enough).
    _isLoading = !hasStructuredOverview(preview);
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
      _faqAvailabilityResolved = false;
      _loadedServiceId = null;
      if (Get.isRegistered<ServiceDetailsTabController>()) {
        Get.find<ServiceDetailsTabController>().resetForNewService();
      }
    }

    final bool previewNeedsOverview =
        hasPreview && !hasStructuredOverview(serviceDetailsModel?.content);
    _isLoading = !hasPreview || previewNeedsOverview;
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
        if (_variantList.isEmpty) {
          final clientResponse = await serviceDetailsRepo.getServiceDetailsDataCached(
            serviceId: serviceId,
            source: DataSourceEnum.client,
          );
          if (clientResponse.isSuccess && clientResponse.response?.statusCode == 200) {
            _applyServiceDetailsBody(clientResponse.response?.body);
          }
        }
        unawaited(_initTabsForService(serviceId));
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
      unawaited(_initTabsForService(serviceId));
    }
  }

  Future<void> _initTabsForService(String serviceId) async {
    try {
      await loadServiceFaqIfNeeded(serviceId, prefetchOnly: true);
    } finally {
      _faqAvailabilityResolved = true;
      if (Get.isRegistered<ServiceDetailsTabController>()) {
        final tabController = Get.find<ServiceDetailsTabController>();
        tabController.initTabController(
          length: tabController.tabLength(hasFaqs: hasFaqs),
        );
      }
      update();
    }
  }

  bool _applyServiceDetailsBody(dynamic body) {
    if (body is! Map || body['response_code'] != 'default_200') {
      return false;
    }

    try {
      serviceDetailsModel = ServiceDetailsModel.fromJson(Map<String, dynamic>.from(body));
    } catch (error, stack) {
      ErrorLogger.record(error, stack, reason: '_applyServiceDetailsBody parse');
      return false;
    }

    final content = serviceDetailsModel?.content;
    if (content == null) {
      return false;
    }

    _loadedServiceId = content.id;
    final parsedVariants = _parseVariants(content);
    _variantList = parsedVariants;
    update();
    return true;
  }

  double get displayLowestPrice {
    if (_variantList.isNotEmpty) {
      return _variantList.first.price;
    }
    return serviceDetailsModel?.content?.resolveLowestPrice().toDouble() ?? 0;
  }

  List<VariantModel> _parseVariants(ServiceModel content) {
    final variants = <VariantModel>[];
    final seen = <String>{};

    void addVariant({
      required String name,
      required double price,
      String? description,
      String? imageFullPath,
    }) {
      final normalizedName = name.trim();
      if (normalizedName.isEmpty) {
        return;
      }
      final dedupeKey = '${normalizedName.toLowerCase()}_$price';
      if (seen.contains(dedupeKey)) {
        return;
      }
      seen.add(dedupeKey);
      variants.add(VariantModel(
        variantName: normalizedName,
        price: price,
        description: description,
        imageFullPath: imageFullPath,
      ));
    }

    final reactFormats = content.variationsReactFormat;
    if (reactFormats != null && reactFormats.isNotEmpty) {
      for (final element in reactFormats) {
        final name = _resolveVariationName(element);
        final price = _resolveVariationPrice(element);
        if (name == null || price == null) {
          continue;
        }
        addVariant(
          name: name,
          price: price,
          description: element.description,
          imageFullPath: element.imageFullPath ?? element.image,
        );
      }
    }

    final zoneWise = content.variationsAppFormat?.zoneWiseVariations;
    if (zoneWise != null && zoneWise.isNotEmpty) {
      for (final element in zoneWise) {
        final name = _resolveBookableVariationName(element);
        final price = element.price;
        if (name == null || price == null) {
          continue;
        }
        addVariant(
          name: name,
          price: price.toDouble(),
          description: element.description,
          imageFullPath: element.imageFullPath ?? element.image,
        );
      }
    }

    if (content.serviceVariants != null && content.serviceVariants!.isNotEmpty) {
      for (final element in content.serviceVariants!) {
        final key = element.variantKey?.trim();
        if (key == null || key.isEmpty) {
          continue;
        }
        final price = _resolveServiceVariantPrice(content, key);
        if (price == null) {
          continue;
        }
        final name = (element.title?.trim().isNotEmpty ?? false)
            ? element.title!.toTitleCase()
            : key.toVariationTitleCase();
        addVariant(
          name: name,
          price: price,
          description: element.description,
          imageFullPath: element.imageFullPath ?? element.image,
        );
      }
    }

    if (content.variations != null && content.variations!.isNotEmpty) {
      final grouped = <String, VariantModel>{};
      for (final element in content.variations!) {
        if (element.price == null) {
          continue;
        }
        final key = (element.variantKey ?? element.variant ?? '').trim();
        if (key.isEmpty) {
          continue;
        }
        final name = (element.variant?.trim().isNotEmpty ?? false)
            ? element.variant!.toTitleCase()
            : key.toVariationTitleCase();
        final existing = grouped[key];
        if (existing == null || element.price! < existing.price) {
          grouped[key] = VariantModel(
            variantName: name,
            price: element.price!,
          );
        }
      }
      for (final element in grouped.values) {
        addVariant(
          name: element.variantName,
          price: element.price,
        );
      }
    }

    variants.sort((a, b) => a.price.compareTo(b.price));
    return variants;
  }

  String? _resolveBookableVariationName(ProviderBookableVariation element) {
    final name = element.variantName?.trim();
    if (name != null && name.isNotEmpty) {
      return name.toTitleCase();
    }
    final key = element.variantKey?.trim();
    if (key != null && key.isNotEmpty) {
      return key.toVariationTitleCase();
    }
    return null;
  }

  double? _resolveServiceVariantPrice(ServiceModel content, String variantKey) {
    final pricing = content.variationPricing?[variantKey];
    double? defaultPrice;
    var useZonePricing = true;

    if (pricing is Map) {
      useZonePricing = pricing['use_zone_pricing'] != false && pricing['use_zone_pricing'] != 0;
      defaultPrice = double.tryParse('${pricing['default_price']}');
      if (!useZonePricing && defaultPrice != null) {
        return defaultPrice;
      }
    }

    if (content.variations != null) {
      double? lowest;
      for (final row in content.variations!) {
        if (row.variantKey != variantKey || row.price == null) {
          continue;
        }
        final price = row.price!.toDouble();
        if (lowest == null || price < lowest) {
          lowest = price;
        }
      }
      if (lowest != null) {
        return lowest;
      }
    }

    if (defaultPrice != null && defaultPrice > 0) {
      return defaultPrice;
    }

    return null;
  }

  String? _resolveVariationName(VariationsReactFormat element) {
    final name = element.variationName?.trim();
    if (name != null && name.isNotEmpty) {
      return name.toTitleCase();
    }
    return null;
  }

  double? _resolveVariationPrice(VariationsReactFormat element) {
    if (element.variationPrice != null) {
      return element.variationPrice;
    }
    final zones = element.zoneWiseVariations;
    if (zones == null || zones.isEmpty) {
      return null;
    }
    double? lowest;
    for (final zone in zones) {
      final price = zone.price;
      if (price == null) {
        continue;
      }
      if (lowest == null || price < lowest) {
        lowest = price;
      }
    }
    return lowest;
  }

  Future<void> loadServiceFaqIfNeeded(
    String serviceId, {
    bool prefetchOnly = false,
  }) async {
    if (serviceId.isEmpty) {
      return;
    }

    if (_faqLoaded) {
      if (!prefetchOnly) {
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
          _updateTabsAfterFaqLoaded();
          if (!prefetchOnly) {
            update();
            unawaited(_refreshServiceFaqInBackground(serviceId));
          }
        }
      }
    } catch (error, stack) {
      ErrorLogger.record(error, stack, reason: 'loadServiceFaqIfNeeded local');
    }

    if (appliedFromCache) {
      return;
    }

    _isLoadingFaq = true;
    if (!prefetchOnly) {
      update();
    }
    await _refreshServiceFaqFromNetwork(serviceId, prefetchOnly: prefetchOnly);
  }

  void _updateTabsAfterFaqLoaded() {
    if (!_faqAvailabilityResolved || !Get.isRegistered<ServiceDetailsTabController>()) {
      return;
    }
    final tabController = Get.find<ServiceDetailsTabController>();
    tabController.initTabController(
      length: tabController.tabLength(hasFaqs: hasFaqs),
    );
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
          _updateTabsAfterFaqLoaded();
          update();
        }
      }
    } catch (error, stack) {
      ErrorLogger.record(error, stack, reason: 'refreshServiceFaqInBackground');
    }
  }

  Future<void> _refreshServiceFaqFromNetwork(
    String serviceId, {
    bool prefetchOnly = false,
  }) async {
    try {
      final clientResponse = await serviceDetailsRepo.getServiceFAQDataCached(
        serviceId: serviceId,
        source: DataSourceEnum.client,
      );
      if (clientResponse.isSuccess && clientResponse.response?.statusCode == 200) {
        _applyServiceFaqBody(clientResponse.response!.body);
        _faqLoaded = true;
        _updateTabsAfterFaqLoaded();
      }
    } catch (error, stack) {
      ErrorLogger.record(error, stack, reason: 'refreshServiceFaqFromNetwork');
    } finally {
      _isLoadingFaq = false;
      if (!prefetchOnly) {
        update();
      } else if (hasFaqs) {
        update();
      }
    }
  }

  bool _applyServiceFaqBody(dynamic body) {
    if (body is! Map || body['response_code'] != 'default_200') {
      return false;
    }
    serviceFaqModel = ServiceFaqModel.fromJson(Map<String, dynamic>.from(body));
    return true;
  }

  void onTabSelected(int index, String serviceId, {required bool hasFaqs}) {
    final tabController = Get.isRegistered<ServiceDetailsTabController>()
        ? Get.find<ServiceDetailsTabController>()
        : null;
    final reviewIndex = tabController?.reviewTabIndex(hasFaqs: hasFaqs) ?? (hasFaqs ? 3 : 2);
    final faqIndex = tabController?.faqTabIndex() ?? 2;

    if (index == 0) {
      tabController?.updateServicePageCurrentState(ServiceTabControllerState.serviceOverview);
    } else if (index == 1) {
      tabController?.updateServicePageCurrentState(ServiceTabControllerState.priceTable);
    } else if (hasFaqs && index == faqIndex) {
      tabController?.updateServicePageCurrentState(ServiceTabControllerState.faq);
      loadServiceFaqIfNeeded(serviceId);
    } else if (index == reviewIndex) {
      tabController?.updateServicePageCurrentState(ServiceTabControllerState.review);
      if (Get.isRegistered<ReviewController>()) {
        Get.find<ReviewController>().loadServiceReviewIfNeeded(serviceId);
      }
    }
  }
}
