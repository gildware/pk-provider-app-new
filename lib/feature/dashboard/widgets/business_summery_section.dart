import 'package:demandium_provider/feature/dashboard/widgets/caash_in_hand_widget.dart';
import 'package:get/get.dart';
import 'package:demandium_provider/util/core_export.dart';

class TopCardSection extends StatelessWidget {
  final JustTheController? toolTip;
  const TopCardSection({super.key, this.toolTip});

  static const Color _monthEarning = Color(0xFF2A9D8F);
  static const Color _totalEarning = Color(0xFF3E9665);
  static const Color _subscribed = Color(0xFF3979E1);
  static const Color _bookingServed = Color(0xFF25274D);

  @override
  Widget build(BuildContext context) {

    return GetBuilder<UserProfileController>(builder: (userProfileController){


      double receivableAmount = double.tryParse(userProfileController.providerModel?.content?.providerInfo?.owner?.account?.accountReceivable ?? "0" ) ?? 0;
      double payableAmount = double.tryParse(userProfileController.providerModel?.content?.providerInfo?.owner?.account?.accountPayable ?? "0") ?? 0 ;

      TransactionType transactionType =  userProfileController.getTransactionType(payableAmount, receivableAmount);


      return GetBuilder<DashboardController>(
        builder: (dashboardController) =>  dashboardController.dashboardTopCards==null?
        const DashboardShimmer():
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            boxShadow: context.customThemeColors.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: Dimensions.paddingSizeDefault),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
                child: Text("business_summery".tr,
                  style: robotoMedium.copyWith(
                    fontSize: Dimensions.fontSizeDefault,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).textTheme.bodyLarge!.color!.withValues(alpha:0.8),
                  ),
                ),
              ),

              Container(
                padding:  const EdgeInsets.symmetric(horizontal:Dimensions.paddingSizeDefault,vertical: Dimensions.paddingSizeSmall),
                width: Get.width,
                child: Column(
                  children:[
                    Row(
                      spacing: Dimensions.paddingSizeSmall,
                      children:[
                        TopCardItem(
                          height: 86,
                          curveColor: _monthEarning,
                          cardColor: _monthEarning,
                          amount: PriceConverter.convertPrice(
                            dashboardController.earningDataModel?.thisMonth?.total ?? 0,
                            isShowLongPrice: false,
                          ),
                          title: "this_month_earnings".tr,
                          iconData: Images.dashboardMonthEarning,
                        ),

                        TopCardItem(
                          height: 86,
                          curveColor: _totalEarning,
                          cardColor: _totalEarning,
                          amount: PriceConverter.convertPrice(
                            dashboardController.dashboardTopCards?.totalEarning ?? 0,
                            isShowLongPrice: false,
                          ),
                          title: "total_earning".tr,
                          iconData: Images.earning,
                        ),
                      ],
                    ),
                    const SizedBox(height: Dimensions.paddingSizeSmall),

                    Row(
                      spacing: Dimensions.paddingSizeSmall,
                      children: [
                        TopCardItem(
                          height: 86,
                          curveColor: _subscribed,
                          cardColor: _subscribed,
                          amount: dashboardController.dashboardTopCards?.totalSubscribedServices?.toString() ?? "0",
                          title: "subscribed_services".tr,
                          iconData: Images.topCardService,
                        ),
                        TopCardItem(
                          height: 86,
                          curveColor: _bookingServed,
                          cardColor: _bookingServed,
                          amount: dashboardController.dashboardTopCards?.totalBookingServed?.toString() ?? "0",
                          title: "total_booking_served".tr,
                          iconData: Images.dashboardBookingServed,
                        ),
                      ],
                    ),
                    const SizedBox(height: Dimensions.paddingSizeSmall),


                    (transactionType == TransactionType.payable || transactionType == TransactionType.adjustAndPayable ) ?
                    TotalCashInHandWidget(toolTip: toolTip,) : const SizedBox(),

                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
