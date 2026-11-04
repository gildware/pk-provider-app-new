import 'package:panun_kaergar_provider/feature/category/model/sub_category_model.dart';

/// Caches sub-category image metadata keyed by id so subscription/dashboard
/// payloads can reuse full rows from the category browse API.
class SubCategoryImageRegistry {
  SubCategoryImageRegistry._();

  static final Map<String, ServiceSubCategoryModel> _byId = {};

  static void registerAll(Iterable<ServiceSubCategoryModel> items) {
    for (final item in items) {
      register(item);
    }
  }

  static void register(ServiceSubCategoryModel item) {
    final id = item.id?.trim();
    if (id == null || id.isEmpty) {
      return;
    }
    final existing = _byId[id];
    if (existing == null || _richness(item) > _richness(existing)) {
      _byId[id] = item;
    }
  }

  static ServiceSubCategoryModel? find(String? id) {
    final key = id?.trim();
    if (key == null || key.isEmpty) {
      return null;
    }
    return _byId[key];
  }

  static bool hasDarkForId(String id) {
    final cached = find(id);
    return cached != null && _hasDark(cached);
  }

  static bool _hasDark(ServiceSubCategoryModel sub) {
    final darkFull = sub.imageDarkFullPath?.trim();
    if (darkFull != null && darkFull.isNotEmpty && darkFull.toLowerCase() != 'null') {
      return true;
    }
    final dark = sub.imageDark?.trim();
    return dark != null && dark.isNotEmpty && dark.toLowerCase() != 'null';
  }

  static int _richness(ServiceSubCategoryModel sub) {
    var score = 0;
    if (_hasDark(sub)) {
      score += 4;
    }
    if (sub.slug?.trim().isNotEmpty == true) {
      score += 2;
    }
    if (sub.imageFullPath?.trim().isNotEmpty == true) {
      score += 1;
    }
    return score;
  }

  static String? firstNonEmpty(String? a, String? b, String? c) {
    for (final value in [a, b, c]) {
      final trimmed = value?.trim();
      if (trimmed != null && trimmed.isNotEmpty && trimmed.toLowerCase() != 'null') {
        return trimmed;
      }
    }
    return null;
  }
}
