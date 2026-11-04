import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:get/get.dart';

class ServiceOverviewShimmer extends StatelessWidget {
  const ServiceOverviewShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final boneColor = Get.isDarkMode
        ? Theme.of(context).cardColor
        : Theme.of(context).shadowColor;
    final maxWidth = MediaQuery.sizeOf(context).width;

    return Center(
      child: Container(
        width: Dimensions.webMaxWidth,
        padding: EdgeInsets.fromLTRB(
          Dimensions.paddingSizeDefault,
          ResponsiveHelper.isMobile(context) ? Dimensions.paddingSizeSmall : Dimensions.paddingSizeDefault,
          Dimensions.paddingSizeDefault,
          Dimensions.paddingSizeDefault,
        ),
        color: ResponsiveHelper.isMobile(context)
            ? Theme.of(context).scaffoldBackgroundColor
            : Colors.transparent,
        child: Shimmer(
          duration: const Duration(seconds: 2),
          enabled: true,
          color: Colors.grey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _bone(boneColor, height: 16, width: maxWidth),
              const SizedBox(height: Dimensions.paddingSizeSmall),
              _bone(boneColor, height: 16, width: maxWidth * 0.92),
              const SizedBox(height: Dimensions.paddingSizeSmall),
              _bone(boneColor, height: 16, width: maxWidth * 0.78),
              const SizedBox(height: Dimensions.paddingSizeSmall),
              _bone(boneColor, height: 16, width: maxWidth * 0.85),
              const SizedBox(height: Dimensions.paddingSizeLarge),
              _bone(boneColor, height: 18, width: maxWidth * 0.4),
              const SizedBox(height: Dimensions.paddingSizeDefault),
              ...List.generate(3, (_) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeDefault),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _bone(boneColor, height: 36, width: 36, radius: 18),
                      const SizedBox(width: Dimensions.paddingSizeSmall),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _bone(boneColor, height: 14, width: maxWidth * 0.35),
                            const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                            _bone(boneColor, height: 12, width: maxWidth * 0.7),
                            const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                            _bone(boneColor, height: 12, width: maxWidth * 0.55),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: Dimensions.paddingSizeSmall),
              _bone(
                boneColor,
                height: 72,
                width: maxWidth,
                radius: Dimensions.radiusDefault,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bone(
    Color color, {
    required double height,
    required double width,
    double radius = Dimensions.radiusDefault,
  }) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
