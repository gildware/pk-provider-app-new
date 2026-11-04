import 'package:panun_kaergar_provider/feature/splash/controller/theme_controller.dart';
import 'package:panun_kaergar_provider/helper/category_dark_icon_helper.dart';
import 'package:panun_kaergar_provider/helper/mobile_app_icon_helper.dart';
import 'package:get/get.dart';

String? _slugifyName(String? name) {
  if (name == null) {
    return null;
  }
  final slug = name
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9\s-]'), '')
      .replaceAll(RegExp(r'[\s_]+'), '-')
      .replaceAll(RegExp(r'-+'), '-');
  return slug.isEmpty ? null : slug;
}

List<String> _darkIconLookupKeys({
  String? slug,
  String? id,
  String? name,
}) {
  final keys = <String>[];
  void add(String? value) {
    if (value != null && value.isNotEmpty && !keys.contains(value)) {
      keys.add(value);
    }
  }

  add(slug);
  add(id);
  add(_slugifyName(name));
  return keys;
}

String resolveCategoryImageUrl({
  String? slug,
  String? id,
  String? name,
  String? image,
  String? imageFullPath,
  String? imageDark,
  String? imageDarkFullPath,
}) {
  final isDark = Get.isRegistered<ThemeController>()
      ? Get.find<ThemeController>().darkTheme
      : Get.isDarkMode;

  if (isDark) {
    final darkFull = imageDarkFullPath?.trim();
    if (darkFull != null && darkFull.isNotEmpty && darkFull.toLowerCase() != 'null') {
      return darkFull;
    }
    final darkFile = imageDark?.trim();
    if (darkFile != null && darkFile.isNotEmpty && darkFile.toLowerCase() != 'null') {
      return MobileAppIconHelper.normalizeMediaUrl(darkFile) ?? darkFile;
    }
    for (final key in _darkIconLookupKeys(slug: slug, id: id, name: name)) {
      final fallback = CategoryDarkIconHelper.urlForSlug(key);
      if (fallback != null && fallback.isNotEmpty) {
        return fallback;
      }
    }
    return '';
  }

  final full = imageFullPath?.trim();
  if (full != null && full.isNotEmpty && full.toLowerCase() != 'null') {
    return full;
  }

  final file = image?.trim();
  if (file != null && file.isNotEmpty && file.toLowerCase() != 'null') {
    return MobileAppIconHelper.normalizeMediaUrl(file) ?? file;
  }

  return '';
}
