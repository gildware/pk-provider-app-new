import 'package:panun_kaergar_provider/feature/category/model/sub_category_model.dart';
import 'package:panun_kaergar_provider/feature/category/repo/service_repo.dart';
import 'package:panun_kaergar_provider/feature/subscriptions/model/subcategory_subscription_model.dart';
import 'package:panun_kaergar_provider/helper/sub_category_image_registry.dart';
import 'package:get/get.dart';

/// Loads full sub-category rows (with dark icons) for subscription cards.
class SubCategoryImageEnricher {
  SubCategoryImageEnricher._();

  static final Set<String> _warmedParentIds = {};
  static final Set<String> _warmingParentIds = {};

  static bool needsWarm(ServiceSubCategoryModel? sub) {
    if (sub?.id == null || sub!.id!.isEmpty) {
      return false;
    }
    if (SubCategoryImageRegistry.hasDarkForId(sub.id!)) {
      return false;
    }
    final darkFull = sub.imageDarkFullPath?.trim();
    if (darkFull != null && darkFull.isNotEmpty && darkFull.toLowerCase() != 'null') {
      return false;
    }
    final dark = sub.imageDark?.trim();
    return dark == null || dark.isEmpty || dark.toLowerCase() == 'null';
  }

  static Future<bool> warmForSubscriptions(List<SubscriptionModelData> items) async {
    final parentIds = <String>{};
    for (final item in items) {
      if (!needsWarm(item.subCategory)) {
        continue;
      }
      final parentId = item.categoryId?.trim();
      if (parentId != null && parentId.isNotEmpty) {
        parentIds.add(parentId);
      }
    }

    final toFetch = parentIds
        .where((id) => !_warmedParentIds.contains(id) && !_warmingParentIds.contains(id))
        .toList();
    if (toFetch.isEmpty) {
      return false;
    }

    if (!Get.isRegistered<ServiceRepo>()) {
      return false;
    }

    _warmingParentIds.addAll(toFetch);
    final repo = Get.find<ServiceRepo>();
    var loadedAny = false;

    await Future.wait(toFetch.map((parentId) async {
      try {
        final response = await repo.getSubCategoryList(parentId, 1);
        if (response.statusCode != 200) {
          return;
        }
        final list = response.body['content']?['data'];
        if (list is! List) {
          return;
        }

        final parsed = <ServiceSubCategoryModel>[];
        for (final raw in list) {
          if (raw is Map) {
            parsed.add(ServiceSubCategoryModel.fromJson(Map<String, dynamic>.from(raw)));
          }
        }
        if (parsed.isNotEmpty) {
          SubCategoryImageRegistry.registerAll(parsed);
          loadedAny = true;
        }
        _warmedParentIds.add(parentId);
      } catch (_) {
        //
      }
    }));

    _warmingParentIds.removeAll(toFetch);
    return loadedAny;
  }
}
