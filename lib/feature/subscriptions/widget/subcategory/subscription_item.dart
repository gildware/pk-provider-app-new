import 'package:panun_kaergar_provider/helper/extension_helper.dart';
import 'package:get/get.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:panun_kaergar_provider/feature/category/helper/subscription_status_helper.dart';

class SubscriptionItem extends StatelessWidget {
   final int index;
   final SubscriptionModelData subscriptionModelData;
   const SubscriptionItem({super.key,required this.subscriptionModelData, required this.index});

  @override
  Widget build(BuildContext context) {

    final services = subscriptionModelData.subCategory?.services;
    final int totalNumberOfServices = services != null
        ? services.where((service) => service.isActive == 1).length
        : (subscriptionModelData.servicesCount
            ?? subscriptionModelData.subCategory?.servicesCount
            ?? 0);

    final isPending = SubscriptionStatusHelper.isPending(
      subscriptionPending: subscriptionModelData.subscriptionPending,
    );
    final canUnsubscribe = SubscriptionStatusHelper.canChange(
      subscriptionPending: subscriptionModelData.subscriptionPending,
    );

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6,horizontal: Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Theme.of(context).hintColor.withValues(alpha: 0.1)),
        color: Theme.of(context).cardColor.withValues(alpha:Get.isDarkMode?0.5:1),
        boxShadow: context.customThemeColors.cardShadow,
      ),

      child: Column(
        children: [
          const SizedBox(height:Dimensions.paddingSizeDefault),
          Row(crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: CategoryIconImage(
                    cacheKey: subscriptionModelData.subCategory?.id ?? '$index',
                    resolveImageUrl: () => subscriptionModelData.subCategory?.resolvedImageUrl ?? '',
                    height: 50,
                    width: 50,
                  ),
                ),
              ),
              subscriptionModelData.subCategory != null ?
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(subscriptionModelData.subCategory?.name ?? "",
                      style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault),
                    ),
                    const SizedBox(height:Dimensions.paddingSizeExtraSmall),

                    Row(
                      children: [
                        Text('subscribed'.tr,
                          style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall,
                            color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha:0.6)
                          ),
                        ),

                        if (subscriptionModelData.createdAt != null)
                          Text(DateConverter.isoStringToLocalDateOnly(subscriptionModelData.createdAt!),
                            style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall,),
                          ),

                      ],
                    ),
                    if (isPending) ...[
                      const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                      Text(
                        SubscriptionStatusHelper.cardButtonLabel(
                          isSubscribed: subscriptionModelData.isSubscribed,
                          subscriptionPending: subscriptionModelData.subscriptionPending,
                          pendingSubscriptionAction: subscriptionModelData.pendingSubscriptionAction,
                        ),
                        style: robotoMedium.copyWith(
                          fontSize: Dimensions.fontSizeSmall,
                          color: context.customThemeColors.warning,
                        ),
                      ),
                    ],
                  ],
                ),
              ) : const SizedBox(),
              const SizedBox(width: Dimensions.paddingSizeDefault),

              PopupMenuButton<int>(
                padding: EdgeInsets.zero,
                menuPadding: EdgeInsets.zero,
                borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
                color: Get.isDarkMode ? Theme.of(context).hintColor : Theme.of(context).cardColor,
                shape:  RoundedRectangleBorder(
                    borderRadius: const BorderRadius.all(Radius.circular(Dimensions.radiusDefault,)),
                    side: BorderSide(color: Theme.of(context).hintColor.withValues(alpha:0.1))
                ),

                icon: Icon(Icons.more_vert, color: Theme.of(context).textTheme.bodyLarge?.color?.withValues(alpha: 0.6),),
                offset: const Offset(0, 40),
                onSelected: (value) {
                  if(value == 1) {
                    ServicesScreen.open(
                      subscriptionModelData: subscriptionModelData,
                      fromPage: 'subscription_details',
                      index: index,
                    );
                  } else if (value == 2) {
                    if (!canUnsubscribe || Get.find<ServiceCategoryController>().isSubscriptionLoading) {
                      return;
                    }
                    int? isSubscribe = subscriptionModelData.isSubscribed;
                    showCustomBottomSheet(
                      isDismissible: false,
                      enableDrag: false,
                      child: SubscribeUnsubscribeBottomSheet(
                      isSubscribe: isSubscribe == 1 ? false : true,
                      subscriptionModelData : subscriptionModelData,
                      index: index, fromPage: 'subscription_list',
                    ),);
                  }
                },

                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 1,
                    child: Row(
                      children: [
                        const SizedBox(width: 5),
                        Text('${'see_services'.tr} ($totalNumberOfServices) ',
                          style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault), maxLines: 2,
                        ),

                        const SizedBox(width: 15),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 2,
                    enabled: canUnsubscribe,
                    child: Row(
                      children: [
                        const SizedBox(width: 5),
                        Text(
                          isPending
                              ? SubscriptionStatusHelper.cardButtonLabel(
                                  isSubscribed: subscriptionModelData.isSubscribed,
                                  subscriptionPending: subscriptionModelData.subscriptionPending,
                                  pendingSubscriptionAction: subscriptionModelData.pendingSubscriptionAction,
                                )
                              : 'Unsubscribe',
                          style: robotoRegular.copyWith(
                            fontSize: Dimensions.fontSizeDefault,
                            color: canUnsubscribe
                                ? null
                                : Theme.of(context).disabledColor,
                          ),
                          maxLines: 2,
                        ),
                        const SizedBox(width: 10),
                      ],
                    ),
                  ),

                ],
              )
            ]
          ),
          const SizedBox(height: Dimensions.paddingSizeSmall),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
            child: SubscriptionBookingStatsGrid(
              stats: [
                SubscriptionBookingStat(
                  title: 'pending'.tr,
                  count: subscriptionModelData.pendingBookingCount,
                  color: context.customThemeColors.warning,
                ),
                SubscriptionBookingStat(
                  title: 'accepted'.tr,
                  count: subscriptionModelData.acceptedBookingCount,
                  color: Theme.of(context).colorScheme.tertiary,
                ),
                SubscriptionBookingStat(
                  title: 'on_hold'.tr,
                  count: subscriptionModelData.onHoldBookingCount,
                  color: Theme.of(context).colorScheme.outline,
                ),
                SubscriptionBookingStat(
                  title: 'ongoing'.tr,
                  count: subscriptionModelData.ongoingBookingCount,
                  color: context.adaptivePrimaryColor,
                ),
                SubscriptionBookingStat(
                  title: 'completed'.tr,
                  count: subscriptionModelData.completedBookingCount,
                  color: Theme.of(context).colorScheme.onSecondaryContainer,
                ),
                SubscriptionBookingStat(
                  title: 'cancelled'.tr,
                  count: subscriptionModelData.canceledBookingCount,
                  color: Theme.of(context).colorScheme.error,
                ),
              ],
            ),
          ),

          const SizedBox(height: Dimensions.paddingSizeDefault),
        ],
      ),
    );

  }
}


class SubscriptionBookingStat {
  final String title;
  final int? count;
  final Color color;

  const SubscriptionBookingStat({
    required this.title,
    required this.count,
    required this.color,
  });
}

class SubscriptionBookingStatsGrid extends StatelessWidget {
  final List<SubscriptionBookingStat> stats;

  const SubscriptionBookingStatsGrid({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int index = 0; index < stats.length; index += 2) ...[
          if (index > 0) const SizedBox(height: Dimensions.paddingSizeExtraSmall),
          Row(
            children: [
              Expanded(
                child: InfoCard(
                  color: stats[index].color,
                  title: stats[index].title,
                  count: stats[index].count,
                ),
              ),
              const SizedBox(width: Dimensions.paddingSizeExtraSmall),
              Expanded(
                child: index + 1 < stats.length
                    ? InfoCard(
                        color: stats[index + 1].color,
                        title: stats[index + 1].title,
                        count: stats[index + 1].count,
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ],
      ],
    );
  }
}


class InfoCard extends StatelessWidget {
  final Color color;
  final String title;
  final int? count;

  const InfoCard({
    super.key,
    required this.color,
    required this.title,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSizeSmall,
        vertical: Dimensions.paddingSizeExtraSmall,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
        color: color.withValues(alpha: 0.07),
      ),
      child: Row(
        children: [
          Text(
            '${count ?? 0}',
            style: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall),
          ),
          const SizedBox(width: Dimensions.paddingSizeExtraSmall),
          Expanded(
            child: Text(
              title,
              style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeExtraSmall),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
