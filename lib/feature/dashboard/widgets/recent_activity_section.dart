import 'package:panun_kaergar_provider/feature/dashboard/widgets/recent_activity_graph.dart';
import 'package:panun_kaergar_provider/feature/dashboard/widgets/recent_activity_list_view.dart';
import 'package:panun_kaergar_provider/helper/extension_helper.dart';
import 'package:get/get.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';


class RecentActivitySection extends StatelessWidget {
  const RecentActivitySection({super.key});


  @override
  Widget build(BuildContext context) {
    return GetBuilder<DashboardController>(builder: (dashboardController){
      final isBiddingEnabled = dashboardController.isBiddingEnabled;
      final hasNormalBookings = dashboardController.dashboardRecentActivityList.isNotEmpty;
      final hasCustomizedBookings =
          isBiddingEnabled && dashboardController.dashboardCustomizedPostList.isNotEmpty;
      final hasBookingStats = dashboardController.totalBookings > 0;

      if (!hasNormalBookings && !hasCustomizedBookings && !hasBookingStats) {
        return const SizedBox();
      }

      return Container(
        decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            boxShadow: context.customThemeColors.cardBottomShadow
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSizeDefault,
              vertical: Dimensions.paddingSizeDefault,
              ),
              child: Row(
                children: [
                  Text("recent_booking_activities".tr,
                    style: robotoMedium.copyWith(
                      fontSize: Dimensions.fontSizeDefault,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).textTheme.bodyLarge!.color!.withValues(alpha:0.8),
                    ),
                  ),
                  const Expanded(child: SizedBox()),
                  InkWell(
                    onTap: () => dashboardController.changeRecentActivityView(),
                    child: Image.asset(dashboardController.showRecentActivityList ? Images.recentActivityGraph : Images.recentActivityList, width: 20, color: context.adaptiveIconColor),
                  ),
                ],
              ),
            ),

            dashboardController.showRecentActivityList ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isBiddingEnabled) TabBar(
                  controller: dashboardController.tabController,
                  unselectedLabelColor: Colors.grey,
                  isScrollable: true,
                  dividerColor: Colors.transparent,
                  indicatorColor: context.tabIndicatorColor,
                  labelColor: context.tabSelectedColor,
                  labelStyle: robotoMedium,
                  indicatorWeight: 1,
                  tabAlignment: TabAlignment.start,

                  tabs:  [
                    SizedBox(height: 35, child:Center(child: Text("normal_booking".tr, style: robotoMedium,)),),
                    SizedBox(height: 35, child:  Center(child: Text("customised_booking".tr, style: robotoMedium,)),
                    ),
                  ],
                  onTap: (index){
                    if(dashboardController.tabController?.index ==0){
                      dashboardController.changeTypeOfShowBookingStatus(status: true);
                    }else{
                      dashboardController.changeTypeOfShowBookingStatus(status: false);
                    }
                  },
                ),
                if (isBiddingEnabled) SizedBox(height: Dimensions.paddingSizeDefault),

                const RecentActivityListView(),
              ],
            ) : const RecentActivityGraph(),
          ],
        ),
      );
    });
  }
}
