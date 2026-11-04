import 'package:panun_kaergar_provider/feature/service_details/helper/service_details_navigation_helper.dart';
import 'package:get/get.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';

class ServiceItem extends StatelessWidget {
  final ServiceModel service;
  const ServiceItem({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    num lowestPrice = service.resolveLowestPrice();
    bool showDiscountedPrice = false;

    Discount discountModel = PriceConverter.discountCalculation(service);
    if (discountModel.minPurchase != null) {
      showDiscountedPrice = discountModel.minPurchase! <= lowestPrice.toDouble();
    }

    final imageFlex = ServiceCardLayout.imageFlex(context);

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
        boxShadow: Get.find<ThemeController>().darkTheme
            ? null
            : context.customThemeColors.cardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: imageFlex,
            child: _buildImageStack(context, service, discountModel),
          ),
          Stack(
            children: [
              Positioned.fill(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _openService(discountModel),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Dimensions.paddingSizeExtraSmall,
                  4,
                  Dimensions.paddingSizeExtraSmall,
                  4,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      service.name ?? '',
                      style: robotoMedium.copyWith(
                        fontSize: Dimensions.fontSizeSmall,
                        height: 1.1,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'start_form'.tr,
                      style: robotoRegular.copyWith(
                        fontSize: Dimensions.fontSizeExtraSmall,
                        height: 1.1,
                        color: Theme.of(context)
                            .textTheme
                            .bodyLarge!
                            .color!
                            .withValues(alpha: .5),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (showDiscountedPrice)
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          PriceConverter.convertPrice(lowestPrice.toDouble()),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: robotoRegular.copyWith(
                            fontSize: Dimensions.fontSizeExtraSmall,
                            height: 1.1,
                            decoration: TextDecoration.lineThrough,
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        showDiscountedPrice
                            ? PriceConverter.convertPrice(
                                lowestPrice.toDouble(),
                                discount: discountModel.discountAmount!.toDouble(),
                                discountType: discountModel.discountAmountType,
                              )
                            : PriceConverter.convertPrice(lowestPrice.toDouble()),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: robotoMedium.copyWith(
                          fontSize: Dimensions.fontSizeSmall,
                          height: 1.1,
                          color: Get.isDarkMode
                              ? Theme.of(context).primaryColorLight
                              : context.tabSelectedColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImageStack(
    BuildContext context,
    ServiceModel service,
    Discount discountModel,
  ) {
    return Stack(
      children: [
        CustomImage(
          image: service.thumbnailFullPath ?? '',
          fit: BoxFit.cover,
          width: double.maxFinite,
          height: double.infinity,
          placeholder: Images.servicePlaceholder,
        ),
        if (discountModel.discountAmount! > 0)
          Align(
            alignment: Alignment.topLeft,
            child: DiscountTagWidget(
              discountAmount: discountModel.discountAmount,
              discountAmountType: discountModel.discountAmountType,
            ),
          ),
        Align(
          alignment: Alignment.bottomRight,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSizeTini,
              vertical: 2,
            ),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.55),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(Dimensions.radiusSmall),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    (service.avgRating ?? 0).toStringAsFixed(2),
                    style: robotoRegular.copyWith(
                      fontSize: Dimensions.fontSizeExtraSmall,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 3),
                Image(image: AssetImage(Images.starIcon), height: 10, width: 10),
                const SizedBox(width: 3),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    '(${service.ratingCount ?? 0})',
                    style: robotoBold.copyWith(
                      color: Colors.white.withValues(alpha: .8),
                      fontSize: Dimensions.fontSizeExtraSmall,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned.fill(
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _openService(discountModel),
            ),
          ),
        ),
      ],
    );
  }

  void _openService(Discount discount) {
    ServiceDetailsNavigationHelper.open(
      serviceId: service.id!,
      discount: discount,
      previewService: service,
    );
  }
}
