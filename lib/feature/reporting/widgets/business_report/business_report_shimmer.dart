import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:get/get.dart';

class BusinessReportShimmer extends StatelessWidget {
  const BusinessReportShimmer({super.key});

  Widget _shimmerBox(
    BuildContext context, {
    required double height,
    double? width,
    BorderRadius? borderRadius,
    BoxShape shape = BoxShape.rectangle,
  }) {
    final color = Get.isDarkMode ? Colors.grey.shade700 : Colors.grey.shade100;
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        shape: shape,
        borderRadius: shape == BoxShape.rectangle
            ? (borderRadius ?? BorderRadius.circular(Dimensions.radiusDefault))
            : null,
        color: color,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final surfaceColor = Theme.of(context).hintColor.withValues(alpha: 0.2);

    return Shimmer(
      duration: const Duration(seconds: 2),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Dimensions.paddingSizeDefault,
                Dimensions.paddingSizeDefault,
                Dimensions.paddingSizeDefault,
                Dimensions.paddingSizeSmall,
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                  color: surfaceColor,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _shimmerBox(
                          context,
                          height: Dimensions.paddingSizeExtraLarge + Dimensions.paddingSizeSmall,
                          width: Dimensions.paddingSizeExtraLarge + Dimensions.paddingSizeSmall,
                          shape: BoxShape.circle,
                        ),
                        const SizedBox(width: Dimensions.paddingSizeDefault),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _shimmerBox(
                                context,
                                height: Dimensions.paddingSizeSmall,
                                width: Dimensions.paddingSizeExtraLarge * 3,
                              ),
                              const SizedBox(height: Dimensions.paddingSizeSmall),
                              _shimmerBox(
                                context,
                                height: Dimensions.paddingSizeSmall,
                                width: Dimensions.paddingSizeExtraLarge * 2,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: Dimensions.paddingSizeLarge),
                    _shimmerBox(
                      context,
                      height: Dimensions.paddingSizeExtraLarge,
                      width: Dimensions.paddingSizeExtraLarge * 4,
                    ),
                  ],
                ),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: Dimensions.paddingSizeDefault,
                vertical: Dimensions.paddingSizeDefault,
              ),
              color: surfaceColor,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _shimmerBox(
                        context,
                        height: Dimensions.paddingSizeLarge,
                        width: Dimensions.paddingSizeLarge,
                        shape: BoxShape.circle,
                      ),
                      const SizedBox(width: Dimensions.paddingSizeSmall),
                      _shimmerBox(
                        context,
                        height: Dimensions.paddingSizeDefault,
                        width: Dimensions.paddingSizeExtraLarge * 4,
                      ),
                    ],
                  ),
                  const SizedBox(height: Dimensions.paddingSizeLarge),
                  SizedBox(
                    height: Dimensions.paddingSizeExtraLarge * 8,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: List.generate(
                            4,
                            (_) => _shimmerBox(
                              context,
                              height: Dimensions.paddingSizeSmall,
                              width: Dimensions.paddingSizeExtraLarge,
                              borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                            ),
                          ),
                        ),
                        const SizedBox(width: Dimensions.paddingSizeSmall),
                        Container(
                          height: Dimensions.paddingSizeExtraLarge * 8,
                          width: 2,
                          color: Get.isDarkMode ? Colors.grey.shade700 : Colors.grey.shade100,
                        ),
                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: _shimmerBox(
                              context,
                              height: 2,
                              width: double.infinity,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Dimensions.paddingSizeSmall),
            ListView.separated(
              separatorBuilder: (context, index) {
                return const SizedBox(height: Dimensions.paddingSizeSmall);
              },
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 5,
              itemBuilder: (context, index) {
                return Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: Dimensions.paddingSizeDefault,
                  ),
                  width: double.infinity,
                  height: Dimensions.paddingSizeExtraLarge * 6,
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        visualDensity: const VisualDensity(horizontal: 0, vertical: -4),
                        leading: _shimmerBox(
                          context,
                          height: Dimensions.paddingSizeLarge,
                          width: Dimensions.paddingSizeSmall,
                        ),
                        horizontalTitleGap: 0,
                        title: _shimmerBox(
                          context,
                          height: Dimensions.paddingSizeExtraSmall,
                          width: Dimensions.paddingSizeLarge,
                        ),
                        trailing: const Padding(
                          padding: EdgeInsets.only(right: Dimensions.paddingSizeLarge * 6),
                          child: SizedBox(),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(
                          left: Dimensions.paddingSizeExtraLarge * 2,
                          right: Dimensions.paddingSizeDefault,
                        ),
                        child: SizedBox(
                          height: Dimensions.paddingSizeExtraLarge * 4,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: List.generate(
                              4,
                              (_) => Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _shimmerBox(
                                    context,
                                    height: Dimensions.paddingSizeExtraSmall,
                                    width: Dimensions.paddingSizeExtraLarge * 2,
                                  ),
                                  _shimmerBox(
                                    context,
                                    height: Dimensions.paddingSizeExtraSmall,
                                    width: Dimensions.paddingSizeLarge,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
