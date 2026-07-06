import 'package:demandium_provider/feature/service_details/model/variant_model.dart';
import 'package:demandium_provider/util/core_export.dart';
import 'package:get/get.dart';

class VariationDetailCard extends StatelessWidget {
  static const double thumbSize = 72;

  final VariantModel variant;

  const VariationDetailCard({super.key, required this.variant});

  Color _cardBackgroundColor(BuildContext context) {
    return Get.isDarkMode
        ? Colors.grey.withValues(alpha: 0.15)
        : const Color(0xFFF5F5F5);
  }

  @override
  Widget build(BuildContext context) {
    final description = (variant.description ?? '').trim();

    return Container(
      padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeExtraSmall),
      decoration: BoxDecoration(
        color: _cardBackgroundColor(context),
        borderRadius: const BorderRadius.all(Radius.circular(Dimensions.paddingSizeDefault)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
              child: CustomImage(
                image: variant.displayImage.isNotEmpty ? variant.displayImage : null,
                height: thumbSize,
                width: thumbSize,
                fit: BoxFit.cover,
                placeholder: Images.servicePlaceholder,
              ),
            ),
            const SizedBox(width: Dimensions.paddingSizeDefault),
            Expanded(
              child: SizedBox(
                height: thumbSize,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      variant.variantName.replaceAll('-', ' ').capitalizeFirst!,
                      style: robotoMedium.copyWith(
                        fontSize: Dimensions.fontSizeDefault,
                        height: 1.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (description.isNotEmpty)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            description,
                            style: robotoRegular.copyWith(
                              fontSize: Dimensions.fontSizeSmall,
                              color: Theme.of(context).hintColor,
                              height: 1.25,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                    else
                      const Spacer(),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          PriceConverter.convertPrice(
                            double.tryParse(variant.price.toString()),
                            isShowLongPrice: true,
                          ),
                          style: robotoMedium.copyWith(
                            color: Get.isDarkMode
                                ? Theme.of(context).primaryColorLight
                                : Theme.of(context).primaryColor,
                            fontSize: Dimensions.fontSizeDefault,
                            height: 1.1,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
