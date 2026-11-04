import 'package:panun_kaergar_provider/helper/extension_helper.dart';
import 'package:get/get.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';

class ReviewItem extends StatelessWidget {
  final Review review;
  final Color? backgroundColor;
  final String? fromPage;
  const ReviewItem({super.key, required this.review, this.backgroundColor, this.fromPage});

  @override
  Widget build(BuildContext context) {
    final variationName = <String>[];
    review.booking?.detail?.forEach((element) {
      if (review.serviceId == element.serviceId) {
        variationName.add(element.variantKey ?? '');
      }
    });
    final variation = variationName.toString().replaceAll('[', '').replaceAll(']', '');
    final serviceLabel = fromPage == 'service' && variation.isNotEmpty
        ? variation
        : review.service?.name ?? '';
    final customerName = review.customer != null
        ? '${review.customer?.firstName ?? ''} ${review.customer?.lastName ?? ''}'.trim()
        : 'customer_not_available'.tr;
    final rating = review.reviewRating ?? 0;

    final bookingDisplayId = (review.bookingReadableId ?? review.booking?.readableId ?? '').trim();
    final hasBookingLink = review.bookingId != null && bookingDisplayId.isNotEmpty;
    final hasMetaLine = hasBookingLink || serviceLabel.isNotEmpty;
    final metaTextStyle = robotoMedium.copyWith(
      fontSize: Dimensions.fontSizeSmall,
      color: context.adaptivePrimaryColor,
    );

    return Container(
      decoration: BoxDecoration(
        color: review.isActive == 0
            ? Theme.of(context).disabledColor.withValues(alpha: Get.isDarkMode ? 0.3 : 0.1)
            : backgroundColor ?? Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        border: Border.all(
          color: Theme.of(context).hintColor.withValues(alpha: Get.isDarkMode ? 0.2 : 0.12),
        ),
      ),
      margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
      child: Padding(
        padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (review.customer != null)
                  ClipRRect(
                    borderRadius: const BorderRadius.all(Radius.circular(50)),
                    child: CustomImage(
                      height: 40,
                      width: 40,
                      image: review.customer?.profileImageFullPath ?? '',
                      placeholder: Images.userPlaceHolder,
                    ),
                  )
                else
                  Container(
                    height: 40,
                    width: 40,
                    decoration: BoxDecoration(
                      color: Theme.of(context).hintColor.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.person, size: 22, color: Theme.of(context).hintColor),
                  ),
                const SizedBox(width: Dimensions.paddingSizeSmall),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              customerName,
                              style: robotoMedium.copyWith(
                                fontSize: Dimensions.fontSizeDefault,
                                color: Theme.of(context).textTheme.bodyLarge?.color,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (review.isActive == 0)
                            Padding(
                              padding: const EdgeInsets.only(left: Dimensions.paddingSizeExtraSmall),
                              child: CustomToolTip(
                                message: 'admin_turn_off_this_review'.tr,
                                iconColor: Theme.of(context).primaryColor.withValues(alpha: 0.7),
                                size: 16,
                              ),
                            ),
                          const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                          Text(
                            review.updatedAt != null
                                ? DateConverter.dateMonthYearTime(
                                    DateConverter.isoUtcStringToLocalDate(review.updatedAt!),
                                  )
                                : '',
                            style: robotoRegular.copyWith(
                              color: Theme.of(context).hintColor.withValues(alpha: 0.8),
                              fontSize: Dimensions.fontSizeExtraSmall,
                            ),
                            textDirection: TextDirection.ltr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.end,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          RatingBar(rating: rating, size: 14),
                          const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                          Text(
                            rating.toStringAsFixed(1),
                            style: robotoBold.copyWith(
                              fontSize: Dimensions.fontSizeSmall,
                              color: Theme.of(context).colorScheme.tertiary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (hasMetaLine) ...[
              const SizedBox(height: Dimensions.paddingSizeExtraSmall),
              Row(
                children: [
                  if (serviceLabel.isNotEmpty)
                    Expanded(
                      child: Text(
                        serviceLabel,
                        style: metaTextStyle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  if (hasBookingLink) ...[
                    if (serviceLabel.isNotEmpty)
                      const SizedBox(width: Dimensions.paddingSizeSmall),
                    InkWell(
                      onTap: () => Get.toNamed(
                        RouteHelper.getBookingDetailsRoute(
                          bookingId: review.bookingId!,
                          fromPage: 'others',
                        ),
                      ),
                      child: Text(
                        '${'booking_id'.tr} #$bookingDisplayId',
                        style: metaTextStyle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),
            ],
            if (review.reviewComment != null && review.reviewComment!.trim().isNotEmpty) ...[
              const SizedBox(height: Dimensions.paddingSizeExtraSmall),
              ReadMoreText(
                review.reviewComment!.trim(),
                trimCollapsedText: 'see_more'.tr,
                trimExpandedText: '  ${'see_less'.tr}',
                trimMode: TrimMode.Line,
                trimLines: 2,
                style: robotoRegular.copyWith(
                  color: Theme.of(context).textTheme.bodyLarge!.color!.withValues(alpha: 0.7),
                  fontSize: Dimensions.fontSizeSmall,
                ),
                textAlign: TextAlign.start,
                moreStyle: robotoMedium.copyWith(
                  fontSize: Dimensions.fontSizeSmall,
                  color: context.adaptivePrimaryColor,
                ),
                lessStyle: robotoMedium.copyWith(
                  fontSize: Dimensions.fontSizeSmall,
                  color: context.adaptivePrimaryColor,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
