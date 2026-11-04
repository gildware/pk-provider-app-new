import 'package:panun_kaergar_provider/helper/extension_helper.dart';
import 'package:get/get.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:panun_kaergar_provider/feature/category/helper/subscription_status_helper.dart';
import 'package:showcaseview/showcaseview.dart';

class SubCategoryView extends StatelessWidget {

  final List<ServiceSubCategoryModel> subCategoryList;
  final GlobalKey subscribeKey;
  const SubCategoryView({super.key, required this.subCategoryList, required this.subscribeKey});
  @override
  Widget build(BuildContext context) {
    return GetBuilder<ServiceCategoryController>(builder: (categoryController) {
    return subCategoryList.isNotEmpty ? Column(
      children: [
        Expanded(
          child: GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: ResponsiveHelper.isTab(context)?2:1,
              mainAxisExtent: 170,
            ),
            controller: Get.find<ServiceCategoryController>().scrollController,
            itemCount: subCategoryList.length,
            physics: const BouncingScrollPhysics(),
            shrinkWrap: true,
            itemBuilder: (context, index) {
              final totalService = subCategoryList[index].servicesCount ?? 0;
              return GetBuilder<ServiceCategoryController>(
                builder: (allServiceController) {
                  return Container(
                    margin: const EdgeInsets.fromLTRB(5, 2, 10,8),
                    decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                    boxShadow: context.customThemeColors.shadow,
                    borderRadius: const BorderRadius.all(Radius.circular(Dimensions.paddingSizeExtraSmall))),
                    child: InkWell(
                      onTap: () => ServicesScreen.open(
                        subcategoryModel: allServiceController.serviceSubCategoryList[index],
                        fromPage: 'category',
                        index: index,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [

                          const SizedBox(height: Dimensions.paddingSizeSmall,),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(width:Dimensions.paddingSizeDefault),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: CategoryIconImage(
                                  cacheKey: subCategoryList[index].id ?? '$index',
                                  resolveImageUrl: () => subCategoryList[index].resolvedImageUrl,
                                  height: 70,
                                  width: 70,
                                  fit: BoxFit.cover,
                                ),
                              ),

                             const SizedBox(width:Dimensions.paddingSizeSmall),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(subCategoryList[index].name.toString(),
                                      style: robotoMedium.copyWith(
                                        fontSize: Dimensions.fontSizeDefault,
                                        height: 1.2,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                    ),
                                    const SizedBox(height: Dimensions.paddingSizeExtraSmall - 2),
                                    Text(subCategoryList[index].description.toString(),
                                      textAlign: TextAlign.left,
                                      style: robotoRegular.copyWith(
                                        fontSize: Dimensions.fontSizeSmall,
                                        height: 1.25,
                                        color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.5),
                                      ),
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width:Dimensions.paddingSizeSmall),
                            ],
                          ),


                           const SizedBox(height: Dimensions.paddingSizeExtraSmall,),
                           Padding(padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
                            child: Divider(thickness: 0.5, color: Theme.of(context).hintColor,),
                          ),

                          Row(
                            children: [

                              Expanded(
                                flex: 2,
                                child: TextButton(
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                      minimumSize: const Size(1, 40),
                                      backgroundColor: Colors.transparent
                                  ),
                                  onPressed: () => ServicesScreen.open(
                                    subcategoryModel: allServiceController.serviceSubCategoryList[index],
                                    fromPage: 'category',
                                    index: index,
                                  ),
                                  child: Text("${'services'.tr} ($totalService)",
                                    style: robotoRegular.copyWith(
                                        fontSize: Get.width < 350 ? Dimensions.fontSizeSmall - 2 : Dimensions.fontSizeDefault,
                                        color: Get.isDarkMode
                                            ? Theme.of(context).primaryColorLight
                                            : context.tabSelectedColor,
                                    ),
                                  ),
                                ),
                              ),

                              Expanded(
                                flex: 3,
                                child: CustomShowCaseWidget(
                                  showcaseKey: subscribeKey,
                                  isActive: index == 0,
                                  child: GetBuilder<ServiceCategoryController>(
                                    builder: (allService) {
                                      final sub = subCategoryList[index];
                                      final isPending = SubscriptionStatusHelper.isPending(
                                        subscriptionPending: sub.subscriptionPending,
                                      );
                                      final isSubscribed = sub.isSubscribed == 1;
                                      final canChange = SubscriptionStatusHelper.canChange(
                                        subscriptionPending: sub.subscriptionPending,
                                      );
                                      return Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                                              side:  BorderSide.none,
                                            ),
                                            minimumSize: Size.zero,
                                            elevation: 0,
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                                            disabledBackgroundColor: isPending
                                                ? context.customThemeColors.warning.withValues(alpha: 0.25)
                                                : Theme.of(context).colorScheme.onSecondaryContainer.withValues(alpha:0.3),
                                            backgroundColor: isPending
                                                ? context.customThemeColors.warning.withValues(alpha: 0.25)
                                                : isSubscribed
                                                ? Theme.of(context).colorScheme.onSecondaryContainer.withValues(alpha:0.3)
                                                : context.filledActionButtonColor,
                                          ),
                                          onPressed: !canChange || allService.isSubscriptionLoading ? null : isSubscribed ? null : () {

                                            Get.find<BusinessSubscriptionController>().openTrialEndBottomSheet().then((isTrail){
                                              if(isTrail){
                                                int? isSubscribe = sub.isSubscribed;
                                                showCustomBottomSheet(
                                                  isDismissible: false,
                                                  enableDrag: false,
                                                  child: SubscribeUnsubscribeBottomSheet(
                                                  isSubscribe: isSubscribe == 1 ? false : true,
                                                  subCategoryModel : sub,
                                                  index: index, fromPage: 'category',
                                                ),);
                                              }
                                            });

                                            },
                                            child: Text(
                                              SubscriptionStatusHelper.cardButtonLabel(
                                                isSubscribed: sub.isSubscribed,
                                                subscriptionPending: sub.subscriptionPending,
                                                pendingSubscriptionAction: sub.pendingSubscriptionAction,
                                              ),
                                              style: robotoRegular.copyWith(
                                                color: isPending
                                                    ? context.customThemeColors.warning
                                                    : isSubscribed
                                                    ? Theme.of(context).colorScheme.onSecondaryContainer
                                                    : Colors.white,
                                                fontSize: Get.width < 350 ? Dimensions.fontSizeSmall - 2 : Dimensions.fontSizeSmall,
                                              ),
                                              maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                ),
                                ),

                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        categoryController.isPaginationLoading?
        CircularProgressIndicator(color: Theme.of(context).hoverColor)
            :const SizedBox.shrink()
      ],
   ) : subCategoryList.isEmpty && !categoryController.isSubCategoryLoading ?
    Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomShowCaseWidget(
            isActive: true,
            showcaseKey: subscribeKey,
            showArrow: false,
            child: SizedBox(),
          ),

          Text("no_sub_category_found".tr,
            style: robotoMedium.copyWith(
              fontSize: 16,
              color: Theme.of(context).primaryColorLight,
            ),
          ),


        ],
      ),
    ) : const SubCategoryItemShimmer();
    });
  }
}


class CustomShowCaseWidget extends StatelessWidget {
  final Widget child;
  final bool isActive;
  final bool showArrow;
  final GlobalKey? showcaseKey;
  const CustomShowCaseWidget({super.key, required this.child, required this.isActive, required this.showcaseKey, this.showArrow = true});

  @override
  Widget build(BuildContext context) {
    return isActive && showcaseKey != null ? Showcase(
      showArrow: showArrow,
      key: showcaseKey!,

      descTextStyle: robotoRegular,
      descriptionPadding: EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: Dimensions.paddingSizeExtraSmall),
      tooltipBackgroundColor: Theme.of(context).scaffoldBackgroundColor,
      tooltipPosition: TooltipPosition.top,
      tooltipActions: [
        TooltipActionButton(type: null, backgroundColor: Colors.transparent),


        TooltipActionButton(
          type: TooltipDefaultActionType.next, name: 'got_it'.tr.toUpperCase(),
          backgroundColor: Colors.transparent,
          textStyle: robotoBold.copyWith(color: context.adaptivePrimaryColor, fontSize: Dimensions.fontSizeLarge),
        ),

        TooltipActionButton(type: null, backgroundColor: Colors.transparent),


      ],
      description: 'you_can_subscribe_to_your_preferred_service'.tr,
      child: child,

    ) : child;
  }
}
