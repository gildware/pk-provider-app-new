import 'package:panun_kaergar_provider/helper/extension_helper.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:get/get.dart';

class ReviewHeading extends StatelessWidget {
  final Rating? rating;
  final bool showTitle;
  final bool compact;
  const ReviewHeading({
    super.key,
    required this.rating,
    this.showTitle = false,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final averageRating = rating?.averageRating ?? 0;
    final totalReviews = rating?.reviewCount ?? rating?.ratingCount ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
         if(showTitle && !compact) Row(children: [
            Text("your_review_rating".tr,
              style: robotoMedium.copyWith(color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha:1)),
              maxLines: 1, overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(width: Dimensions.paddingSizeExtraSmall,),
            CustomToolTip(
              message: "avg_review_tooltip_hint_text".tr,
              iconColor: context.adaptivePrimaryColor,
              preferredDirection: AxisDirection.down,
            ),
         ]),
        if(showTitle && !compact) const SizedBox(height: Dimensions.paddingSizeSmall,),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? Dimensions.paddingSizeDefault : Dimensions.paddingSizeLarge,
            vertical: compact ? Dimensions.paddingSizeSmall : Dimensions.paddingSizeDefault,
          ),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: const BorderRadius.all(Radius.circular(5)),
            boxShadow: context.customThemeColors.cardShadow,
          ),
          child: Column(
            children: [
              Text(
                averageRating.toStringAsFixed(1),
                style: robotoBold.copyWith(
                  color: Theme.of(context).colorScheme.tertiary,
                  fontSize: compact ? 26 : 32,
                ),
              ),
              RatingBar(rating: averageRating, size: compact ? 16 : 20,),
              const SizedBox(height: Dimensions.paddingSizeExtraSmall,),
              Text(
                '$totalReviews ${'review'.tr}',
                style: robotoRegular.copyWith(
                  color: Theme.of(context).textTheme.bodyLarge!.color!.withValues(alpha:.6),
                  fontSize: Dimensions.fontSizeSmall,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
