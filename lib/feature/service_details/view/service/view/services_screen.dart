import 'package:panun_kaergar_provider/helper/extension_helper.dart';
import 'package:get/get.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:panun_kaergar_provider/feature/category/helper/subscription_status_helper.dart';


class ServicesScreen extends StatefulWidget {
   final int index;
   final ServiceSubCategoryModel? subcategoryModel;
   final SubscriptionModelData? subscriptionModelData;
   final String fromPage;

   const ServicesScreen({
     super.key,this.subcategoryModel,
     this.subscriptionModelData,
     required this.index,
     required this.fromPage,
   });

  static String resolveSubCategoryId({
    ServiceSubCategoryModel? subcategoryModel,
    SubscriptionModelData? subscriptionModelData,
  }) {
    return subcategoryModel?.id ?? subscriptionModelData?.subCategoryId ?? '';
  }

  static void open({
    required int index,
    ServiceSubCategoryModel? subcategoryModel,
    SubscriptionModelData? subscriptionModelData,
    required String fromPage,
  }) {
    final subCategoryId = resolveSubCategoryId(
      subcategoryModel: subcategoryModel,
      subscriptionModelData: subscriptionModelData,
    );
    Get.find<ServiceCategoryController>().prepareServiceListForSubcategory(subCategoryId);
    Get.to(
      () => ServicesScreen(
        subcategoryModel: subcategoryModel,
        subscriptionModelData: subscriptionModelData,
        fromPage: fromPage,
        index: index,
      ),
      opaque: true,
      transition: Transition.cupertino,
    );
  }

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {


  @override
  void initState() {
    super.initState();
    final serviceCategoryController = Get.find<ServiceCategoryController>();
    serviceCategoryController.prepareServiceListForSubcategory(
      ServicesScreen.resolveSubCategoryId(
        subcategoryModel: widget.subcategoryModel,
        subscriptionModelData: widget.subscriptionModelData,
      ),
    );
    serviceCategoryController.clearSearchController(shouldUpdate: false);
  }

  @override
  Widget build(BuildContext context) {

    return GetBuilder<SubcategorySubscriptionController>(
      builder: (_) => GetBuilder<DashboardController>(
        builder: (_) => GetBuilder<ServiceCategoryController>(builder: (allServiceController){
      ServiceSubCategoryModel? liveSubCategory = widget.subcategoryModel;
      if (widget.fromPage == 'category' &&
          widget.index >= 0 &&
          widget.index < allServiceController.serviceSubCategoryList.length) {
        liveSubCategory = allServiceController.serviceSubCategoryList[widget.index];
      }

      SubscriptionModelData? liveSubscriptionData = widget.subscriptionModelData;
      final subCategoryId = liveSubCategory?.id ?? widget.subscriptionModelData?.subCategoryId;
      if (subCategoryId != null) {
        if (widget.fromPage == 'dashboard' && Get.isRegistered<DashboardController>()) {
          for (final item in Get.find<DashboardController>().dashboardSubscriptionList) {
            if (item.subCategoryId == subCategoryId) {
              liveSubscriptionData = item;
              break;
            }
          }
        } else if ((widget.fromPage == 'subscription_list' || widget.fromPage == 'subscription_details') &&
            Get.isRegistered<SubcategorySubscriptionController>()) {
          for (final item in Get.find<SubcategorySubscriptionController>().subscriptionList) {
            if (item.subCategoryId == subCategoryId) {
              liveSubscriptionData = item;
              break;
            }
          }
        }
      }

      final subscriptionData = liveSubscriptionData;
      final isSubscribed = liveSubCategory?.isSubscribed == 1 || subscriptionData?.isSubscribed == 1;
      final subscriptionPending = liveSubCategory?.subscriptionPending ?? subscriptionData?.subscriptionPending;
      final pendingAction = liveSubCategory?.pendingSubscriptionAction ?? subscriptionData?.pendingSubscriptionAction;
      final isPending = SubscriptionStatusHelper.isPending(subscriptionPending: subscriptionPending);
      final canChange = SubscriptionStatusHelper.canChange(subscriptionPending: subscriptionPending);

      return  Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: CustomAppBar(title: widget.subcategoryModel?.name ?? widget.subscriptionModelData?.subCategory?.name ??""),
        body: Padding(padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
          child: allServiceController.serviceList !=null ? Column(
            children: [
              Expanded(
                child: Column(
                  children: [
                
                    Padding(padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeDefault),
                      child: Center(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(text: "${allServiceController.serviceList?.length.toString()} ",
                                  style: robotoBold.copyWith(color: Theme.of(context).primaryColorLight)),
                              TextSpan(text: 'services_available'.tr, style: robotoRegular),
                            ],
                          ),
                        ),
                      ),
                    ),
                
                    ServiceSearchWidget(subcategoryId:  widget.subcategoryModel?.id ?? widget.subscriptionModelData?.subCategoryId ??"",),
                    const SizedBox(height: Dimensions.paddingSizeDefault,),
                
                    allServiceController.searchServiceList == null && !allServiceController.isSearchComplete ?
                
                    const SearchedServiceListShimmer() :
                    allServiceController.searchServiceList != null && allServiceController.isSearchComplete ?
                
                    ServiceListView(serviceList: allServiceController.searchServiceList!) :
                
                    ServiceListView(serviceList: allServiceController.serviceList!)
                  ],
                ),
              ),

              (allServiceController.serviceList !=null  && allServiceController.searchServiceList == null && allServiceController.isSearchComplete) ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
                height: 85,
                width: Get.width,
                color: Theme.of(context).colorScheme.surface,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    fixedSize : const Size(100, 40),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side:  BorderSide.none,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                    backgroundColor: isPending
                        ? context.customThemeColors.warning.withValues(alpha: 0.85)
                        : isSubscribed
                        ? Colors.orangeAccent.shade400
                        : Theme.of(context).primaryColor,
                    disabledBackgroundColor: context.customThemeColors.warning.withValues(alpha: 0.25),
                  ),

                  onPressed: !canChange || allServiceController.isSubscriptionLoading ? null : (){
                    Get.find<BusinessSubscriptionController>().openTrialEndBottomSheet().then((isTrial){
                      if(isTrial){
                        int? isSubscribe = isSubscribed ? 1 : 0;
                        showCustomBottomSheet(
                          isDismissible: false,
                          enableDrag: false,
                          child: SubscribeUnsubscribeBottomSheet(
                          isSubscribe: isSubscribe == 1 ? false : true,
                          subCategoryModel : liveSubCategory,
                          subscriptionModelData: subscriptionData,
                          index: widget.index,
                          fromPage: widget.fromPage,
                        ),);
                      }
                    });
                  },
                  child: Text(
                    SubscriptionStatusHelper.detailButtonLabel(
                      isSubscribed: isSubscribed ? 1 : 0,
                      subscriptionPending: subscriptionPending,
                      pendingSubscriptionAction: pendingAction,
                    ),
                    style: robotoRegular.copyWith(
                      fontSize:Dimensions.fontSizeDefault,
                      color:light.cardColor,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ) : const SizedBox(),


            ],
          ) : const ServiceListShimmer(),
        ),

      );
    }),
      ),
    );
  }
}
