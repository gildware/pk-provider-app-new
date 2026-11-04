import 'package:panun_kaergar_provider/helper/extension_helper.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:get/get.dart';

class ReviewSummarySection extends StatelessWidget {
  final Rating? rating;
  final bool showTitle;

  const ReviewSummarySection({
    super.key,
    required this.rating,
    this.showTitle = false,
  });

  @override
  Widget build(BuildContext context) {
    final chartRating = rating ??
        Rating(
          ratingCount: 0,
          averageRating: 0,
          ratingGroupCount: [],
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showTitle) ...[
          Row(
            children: [
              Text(
                'your_review_rating'.tr,
                style: robotoMedium.copyWith(
                  color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 1),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(width: Dimensions.paddingSizeExtraSmall),
              CustomToolTip(
                message: 'avg_review_tooltip_hint_text'.tr,
                iconColor: context.adaptivePrimaryColor,
                preferredDirection: AxisDirection.down,
              ),
            ],
          ),
          const SizedBox(height: Dimensions.paddingSizeSmall),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              flex: 2,
              child: ReviewHeading(rating: rating, compact: true),
            ),
            const SizedBox(width: Dimensions.paddingSizeSmall),
            Expanded(
              flex: 3,
              child: ReviewLinearChart(rating: chartRating),
            ),
          ],
        ),
      ],
    );
  }
}
