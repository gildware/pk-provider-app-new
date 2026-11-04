
import 'package:panun_kaergar_provider/feature/payments/controller/payments_controller.dart';
import 'package:panun_kaergar_provider/feature/payement_information/controller/payment_info_controller.dart';
import 'package:panun_kaergar_provider/feature/advertisement/view/advertisement_list_screen.dart';
import 'package:panun_kaergar_provider/helper/booking_alert_watcher.dart';
import 'package:panun_kaergar_provider/helper/inbox_notification_watcher.dart';
import 'package:panun_kaergar_provider/helper/connectivity_watcher.dart';
import 'package:panun_kaergar_provider/helper/get_di.dart' as di;
import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:get/get.dart';


class BottomNavScreen extends StatefulWidget {
  final int pageIndex;
  final bool formTutorial;

  static Future<void> loadData({int pageIndex = 0}) async {
    await SilentApiContext.run(() async {
      Get.find<DashboardController>().getDashboardData(reload: true);
      Get.find<DashboardController>().getEarningData();
      Get.find<PaymentsController>().loadOverview();
      Get.find<UserProfileController>().getProviderInfo(reload: true);
      Get.find<ServiceCategoryController>().getCategoryList(shouldUpdate: true, reloadSubcategory: true);
      Get.find<LocalizationController>().filterLanguage(shouldUpdate: false);
      await Get.find<ConversationController>().getChannelList(1, type: "customer");
      await Get.find<ConversationController>().getUnreadChatCount(prefetchChannels: false);
      // SERVICEMAN_DISABLED
      if (AppFeatureFlags.servicemanEnabled) {
        Get.find<ConversationController>().getChannelList(1, type: "serviceman");
        Get.find<ServicemanSetupController>().getAllServicemanList(1, reload: true, status: 'all');
      }
      await Get.find<UserProfileController>().getProviderInfo(reload: true).then((isProviderModelAvailable) {
        Get.find<BusinessSubscriptionController>().getSubscriptionPackageList();
        if (pageIndex != 1) {
          Get.find<BusinessSubscriptionController>().openTrialEndBottomSheet();
        }
        Get.find<UserProfileController>().trialWidgetShow(route: "");
      });
      await Get.find<AuthController>().updateToken();
      if (Get.isRegistered<InAppCallController>() &&
          InAppCallController.isFeatureEnabledFromConfig()) {
        await Get.find<InAppCallController>().loadConfig();
      }
      Get.find<PaymentInfoController>().getPaymentMethods(isUpdate: false, isReload: false);
      Get.find<NotificationController>().getUnreadNotificationCount();
      di.ensureOpenRequestDependencies();
      if (Get.isRegistered<OpenRequestController>()) {
        unawaited(Get.find<OpenRequestController>().getList(1));
      }
    });
  }

  const BottomNavScreen({super.key, required this.pageIndex, this.formTutorial = false});

  @override
  BottomNavScreenState createState() => BottomNavScreenState();
}

class BottomNavScreenState extends State<BottomNavScreen> {
  PageController? _pageController;
  int _pageIndex = 0;
  List<Widget>? _screens;
  bool _canExit = GetPlatform.isWeb ? true : false;

  /// Bidding/post system — controlled by admin (Mobile App Management → App Features).
  bool get _isBiddingEnabled =>
      Get.find<SplashController>().configModel.content?.biddingStatus == 1;

  bool get _isAdvertisementEnabled =>
      Get.isRegistered<UserProfileController>() &&
      Get.find<UserProfileController>().isAdvertisementFeatureVisible;

  int get _openRequestTabIndex => 2;

  int get _biddingTabIndex => 3;

  int get _adsTabIndex => _isBiddingEnabled ? 4 : 3;

  int get _moreTabIndex {
    int index = 3;
    if (_isBiddingEnabled) {
      index++;
    }
    if (_isAdvertisementEnabled) {
      index++;
    }
    return index;
  }

  @override
  void initState() {
    super.initState();

    if (!Get.find<AuthController>().isLoggedIn()) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Get.offAllNamed(RouteHelper.getSignInRoute('LogIn'));
      });
      return;
    }

    if(!widget.formTutorial) {
      BottomNavScreen.loadData(pageIndex: widget.pageIndex);
    }
    di.ensureOpenRequestDependencies();
    final initialPage = widget.pageIndex;
    _pageIndex = initialPage;
    _pageController = PageController(initialPage: initialPage);

    Future.delayed(const Duration(seconds: 1), () {
      setState(() {});
    });

    if (Get.isRegistered<BookingAlertWatcher>()) {
      Get.find<BookingAlertWatcher>().start();
    }
    if (Get.isRegistered<InboxNotificationWatcher>()) {
      Get.find<InboxNotificationWatcher>().start();
    }
    if (Get.isRegistered<ConnectivityWatcher>()) {
      Get.find<ConnectivityWatcher>().start();
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(MobileAppIconHelper.ensureReady(context));
      }
    });
  }

  @override
  void dispose() {
    if (Get.isRegistered<BookingAlertWatcher>()) {
      Get.find<BookingAlertWatcher>().stop();
    }
    if (Get.isRegistered<InboxNotificationWatcher>()) {
      Get.find<InboxNotificationWatcher>().stop();
    }
    if (Get.isRegistered<ConnectivityWatcher>()) {
      Get.find<ConnectivityWatcher>().stop();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.of(context).padding;

    return CustomPopScopeWidget(
      onPopInvoked: (){
        if (_pageIndex != 0) {
          _setPage(0);
        } else {
          if(_canExit) {
            SystemNavigator.pop();
          }else {
            showCustomSnackBar('back_press_again_to_exit'.tr,  type: ToasterMessageType.info);
            _canExit = true;
            Timer(const Duration(seconds: 2), () {
              _canExit = false;
            });
          }
        }
      },
      // Rebuild bottom nav + screens when profile loads so ads tab appears without
      // waiting for a tab tap (ads visibility depends on async canUseAdvertisement).
      child: GetBuilder<UserProfileController>(
        builder: (userProfileController) {
          return GetBuilder<SplashController>(
            builder: (splashController) {
              final int advertisementCount =
                  Get.find<DashboardController>().additionalInfoCount?.advertisementCount ?? 0;

              _screens = [
                const DashBoardScreen(),
                const BookingRequestScreen(),
                const OpenRequestScreen(),
                // Post/bidding tab — hidden unless enabled via admin (Mobile App Management → App Features).
                if (_isBiddingEnabled) const CustomerRequestListScreen(embeddedInBottomNav: true),
                if (_isAdvertisementEnabled)
                  AdvertisementListScreen(
                    embeddedInBottomNav: true,
                    isDataAvailable: advertisementCount != 0,
                  ),
                Text("more".tr),
              ];

              final bool showPostBadge = splashController.showRedDotIconForCustomBooking;

              return Scaffold(
                bottomNavigationBar: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const ConnectivityBanner(),
                    Container(
                      padding: EdgeInsets.only(
                        top: Dimensions.paddingSizeDefault,
                        bottom: padding.bottom > 15 ? 0 : Dimensions.paddingSizeDefault,
                      ),
                      decoration: BoxDecoration(
                          color: Get.isDarkMode?Theme.of(context).colorScheme.surface:Theme.of(context).primaryColor,
                          boxShadow:[
                            BoxShadow(
                              offset: const Offset(0, 1),
                              blurRadius: 5,
                              color: context.adaptivePrimaryColor.withValues(alpha:0.5),
                            )]
                      ),
                      child: SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeExtraSmall),
                          child: Row(children: [
                            _getBottomNavItem(0, iconKey: 'bottom_dashboard', fallbackAsset: Images.dashboard, title: 'dashboard'.tr),
                            _getBottomNavItem(1, iconKey: 'bottom_requests', fallbackAsset: Images.requests, title: 'requests'.tr),
                            Expanded(
                              child: GetBuilder<OpenRequestController>(
                                builder: (openRequest) => _getBottomNavItem(
                                  _openRequestTabIndex,
                                  iconKey: 'bottom_open_request',
                                  fallbackAsset: Images.openJobs,
                                  title: 'open_request'.tr,
                                  badgeCount: openRequest.pendingActionCount,
                                  wrapInExpanded: false,
                                ),
                              ),
                            ),
                            // Post/bidding tab — hidden unless enabled via admin (Mobile App Management → App Features).
                            if (_isBiddingEnabled)
                              _getBottomNavItem(
                                _biddingTabIndex,
                                iconKey: 'post',
                                fallbackAsset: Images.customPostIcon,
                                title: 'post'.tr,
                                showBadge: showPostBadge,
                              ),
                            if (_isAdvertisementEnabled)
                              _getBottomNavItem(
                                _adsTabIndex,
                                iconKey: 'bottom_advertisements',
                                fallbackAsset: Images.menuAdvertisement,
                                title: 'advertisements'.tr,
                              ),
                            _getBottomNavItem(_moreTabIndex, iconKey: 'bottom_more', fallbackAsset: Images.more, title: 'more'.tr),
                          ]),
                        ),
                      ),
                    ),
                  ],
                ),
                body: PageView.builder(
                  controller: _pageController,
                  itemCount: _screens!.length,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    return _screens![index];
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _setPage(int pageIndex) async {
    if(pageIndex == _moreTabIndex) {
      Get.find<UserProfileController>().trialWidgetShow(route: "show-dialog");
      await MobileAppIconHelper.ensureReady(context);
      if (!mounted) {
        return;
      }
      Get.bottomSheet(
        const MenuScreen(),
        backgroundColor: Colors.transparent, isScrollControlled: true,
        barrierColor: Colors.black.withValues(alpha:Get.isDarkMode ? 0.7 : 0.6 ),
      ).then((_){
        Get.find<UserProfileController>().trialWidgetShow(route: "");
      });
    } else if (_isBiddingEnabled && pageIndex == _biddingTabIndex) {
      _openPostTab();
    } else if (_isAdvertisementEnabled && pageIndex == _adsTabIndex) {
      _openAdvertisementsTab();
    } else {
      setState(() {
        _pageController?.jumpToPage(pageIndex);
        _pageIndex = pageIndex;
      });
    }
  }

  void _openAdvertisementsTab() {
    if (!Get.find<UserProfileController>().isAdvertisementFeatureVisible) {
      return;
    }
    Get.find<BusinessSubscriptionController>().openTrialEndBottomSheet().then((isTrial) {
      if (!isTrial) {
        return;
      }
      if (!Get.find<UserProfileController>().checkAvailableFeatureInSubscriptionPlan(featureType: 'advertisement')) {
        return;
      }
      if (!mounted) {
        return;
      }
      setState(() {
        _pageController?.jumpToPage(_adsTabIndex);
        _pageIndex = _adsTabIndex;
      });
    });
  }

  void _openPostTab() {
    if (Get.find<SplashController>().configModel.content?.biddingStatus != 1) {
      showCustomSnackBar('custom_booking_request'.tr, type: ToasterMessageType.info);
      return;
    }

    Get.find<BusinessSubscriptionController>().openTrialEndBottomSheet().then((isTrial) {
      if (!isTrial) {
        return;
      }
      if (!Get.find<UserProfileController>().checkAvailableFeatureInSubscriptionPlan(featureType: 'bidding')) {
        return;
      }
      if (!mounted) {
        return;
      }
      setState(() {
        _pageController?.jumpToPage(_biddingTabIndex);
        _pageIndex = _biddingTabIndex;
      });
    });
  }

  Widget _getBottomNavItem(
    int index, {
    required String iconKey,
    required String fallbackAsset,
    required String title,
    bool applyTint = true,
    bool showBadge = false,
    int badgeCount = 0,
    bool wrapInExpanded = true,
  }) {
    final bool isSelected = _pageIndex == index;
    final Color selectedColor = Colors.white;
    final Color unselectedColor = Colors.grey.shade400;

    Widget iconWidget = MobileAppIconHelper.icon(
      key: iconKey,
      fallbackAsset: fallbackAsset,
      width: applyTint ? 17 : 20,
      height: applyTint ? 17 : 20,
      color: applyTint ? (isSelected ? selectedColor : unselectedColor) : null,
    );

    if (badgeCount > 0) {
      iconWidget = Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          iconWidget,
          Positioned(
            right: -8,
            top: -6,
            child: Container(
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.error,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Theme.of(context).cardColor, width: 1),
              ),
              alignment: Alignment.center,
              child: Text(
                badgeCount > 99 ? '99+' : badgeCount.toString(),
                style: robotoBold.copyWith(
                  color: Colors.white,
                  fontSize: 9,
                ),
              ),
            ),
          ),
        ],
      );
    } else if (showBadge) {
      iconWidget = Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          iconWidget,
          Positioned(
            right: -1,
            top: -1,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.error,
                shape: BoxShape.circle,
                border: Border.all(color: Theme.of(context).cardColor, width: 1),
              ),
            ),
          ),
        ],
      );
    }

    final item = InkWell(
      onTap: () => _setPage(index),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        iconWidget,
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),
        Text(title, style: robotoRegular.copyWith(
          fontSize: Dimensions.fontSizeSmall,
          color: isSelected ? selectedColor : unselectedColor,
        )),
      ]),
    );

    return wrapInExpanded ? Expanded(child: item) : item;
  }

}
