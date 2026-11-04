import 'package:panun_kaergar_provider/feature/splash/controller/theme_controller.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:get/get.dart';

class CategoryIconImage extends StatelessWidget {
  final String cacheKey;
  final String Function() resolveImageUrl;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final String? placeholder;

  const CategoryIconImage({
    super.key,
    required this.cacheKey,
    required this.resolveImageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.placeholder,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(builder: (themeController) {
      final url = resolveImageUrl();
      return CustomImage(
        key: ValueKey('$cacheKey-${themeController.darkTheme}-$url'),
        width: width,
        height: height,
        fit: fit,
        placeholder: placeholder ?? Images.categoryPlaceholder,
        image: url,
      );
    });
  }
}
