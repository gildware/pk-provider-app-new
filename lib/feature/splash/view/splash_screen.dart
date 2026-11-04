import 'package:panun_kaergar_provider/helper/app_startup.dart';
import 'package:panun_kaergar_provider/helper/auth_session_helper.dart';
import 'package:panun_kaergar_provider/helper/error_logger.dart';
import 'package:panun_kaergar_provider/helper/version.dart';
import 'package:get/get.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';

class SplashScreen extends StatefulWidget {
  final NotificationBody? body;
  const SplashScreen({super.key, required this.body});

  @override
  SplashScreenState createState() => SplashScreenState();
}

class SplashScreenState extends State<SplashScreen> {
  final GlobalKey<ScaffoldState> _globalKey = GlobalKey();

  StreamSubscription<List<ConnectivityResult>>? _onConnectivityChanged;
  bool _configFailed = false;
  bool _routeInFlight = false;

  @override
  void initState() {
    super.initState();

    bool firstTime = true;
    _onConnectivityChanged = Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> result) {
      if (!firstTime && Get.currentRoute.contains(RouteHelper.splash)) {
        final isConnected = !result.every((status) => status == ConnectivityResult.none);
        if (isConnected) {
          _route();
        }
      }
      firstTime = false;
    });

    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await Get.find<SplashController>().initSharedData();
    await Get.find<AuthRepo>().preloadRememberMeCredentials();
    await AuthSessionHelper.syncFromStorage();

    if (Get.find<AuthController>().isLoggedIn()) {
      // FCM token sync must not block leaving splash (can hang on iOS/APNs).
      unawaited(Get.find<AuthController>().updateToken().catchError((Object e, StackTrace stack) {
        ErrorLogger.record(e, stack, reason: 'splash updateToken');
      }));
    }

    _route();
  }

  @override
  void dispose() {
    super.dispose();
    _onConnectivityChanged?.cancel();
  }

  void _route() {
    if (_routeInFlight) {
      return;
    }
    _routeInFlight = true;
    if (mounted) {
      setState(() => _configFailed = false);
    }

    Get.find<SplashController>().getConfigData(
      backgroundClientRefresh: true,
    ).then((isSuccess) async {
      if (!isSuccess) {
        _routeInFlight = false;
        if (mounted) setState(() => _configFailed = true);
        return;
      }

      // Never await permission / FCM / downloader init on the splash critical path.
      unawaited(AppStartup.ensureDeferredReady().catchError((Object e, StackTrace stack) {
        ErrorLogger.record(e, stack, reason: 'splash ensureDeferredReady');
      }));

      if (!mounted) {
        _routeInFlight = false;
        return;
      }

      // Precache branding icons in the background — do not block navigation.
      unawaited(
        MobileAppIconHelper.ensureReady(context)
            .timeout(const Duration(seconds: 3))
            .catchError((Object e, StackTrace stack) {
          ErrorLogger.record(e, stack, reason: 'splash precache mobile icons');
        }),
      );

      if (!ResponsiveHelper.isWeb()) {
        unawaited(DigitalPaymentLauncher.tryResumePendingVerification());
      }

      final notificationBody = widget.body ?? AppStartup.initialNotificationBody;

      try {
        await _navigateFromSplash(notificationBody);
      } catch (e, stack) {
        ErrorLogger.record(e, stack, reason: 'splash navigation');
        if (mounted) setState(() => _configFailed = true);
      } finally {
        _routeInFlight = false;
      }
    }).catchError((Object e, StackTrace stack) {
      _routeInFlight = false;
      ErrorLogger.record(e, stack, reason: 'splash getConfigData');
      if (mounted) setState(() => _configFailed = true);
    });
  }

  Future<void> _navigateFromSplash(NotificationBody? notificationBody) async {
    if (_checkAvailableUpdate()) {
      Get.offNamed(RouteHelper.getUpdateRoute(true));
    } else if (_checkMaintenanceModeActive() && !AppConstants.avoidMaintenanceMode) {
      Get.offAllNamed(RouteHelper.getMaintenanceRoute());
      Get.find<AuthController>().unsubscribeToken();
    } else {
      PriceConverter.getCurrency();
      if (notificationBody != null) {
        _notificationRoute(notificationBody);
      } else if (AppConstants.enableLanguageSelection &&
          Get.find<SplashController>().showInitialLanguageScreen()) {
        Get.offNamed(RouteHelper.getLanguageScreenRoute());
      } else if (Get.find<SplashController>().isShowOnboardingScreen()) {
        Get.offNamed(RouteHelper.onBoardScreen);
      } else if (Get.find<AuthController>().isLoggedIn()) {
        // Profile/payments/zones load on home (BottomNavScreen.loadData).
        // Awaiting them here was a common multi-API hang on splash.
        unawaited(
          Get.find<UserProfileController>().getProviderInfo().catchError((Object e, StackTrace stack) {
            ErrorLogger.record(e, stack, reason: 'splash getProviderInfo');
            return false;
          }),
        );
        Get.offNamed(RouteHelper.getInitialRoute());
      } else {
        Get.offNamed(RouteHelper.getSignInRoute('LogIn'));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      key: _globalKey,
      body: GetBuilder<SplashController>(builder: (splashController) {
        if (_configFailed) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'failed_to_load_configuration'.tr,
                    textAlign: TextAlign.center,
                    style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeLarge),
                  CustomButton(btnTxt: 'retry'.tr, onPressed: _route),
                ],
              ),
            ),
          );
        }
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MobileAppIconHelper.loginLogo(
                width: Dimensions.logoWidth,
                bundledOnly: true,
              ),
              const SizedBox(height: Dimensions.paddingSizeLarge),
              Text(
                AppConstants.appUser,
                style: robotoBold.copyWith(
                  fontSize: 20,
                  color: context.adaptivePrimaryColor,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  bool _checkAvailableUpdate (){
    ConfigModel? configModel = Get.find<SplashController>().configModel;
    final localVersion = Version.parse(AppConstants.appVersion);
    final serverVersion = Version.parse(GetPlatform.isAndroid
        ? configModel.content?.minimumVersion?.minVersionForAndroid ?? ""
        :  configModel.content?.minimumVersion?.minVersionForIos ?? ""
    );
    return localVersion.compareTo(serverVersion) == -1;
  }

  bool _checkMaintenanceModeActive(){
    final ConfigModel configModel = Get.find<SplashController>().configModel;
    return (configModel.content?.maintenanceMode?.maintenanceStatus == 1 && configModel.content?.maintenanceMode?.selectedMaintenanceSystem?.providerApp == 1);
  }

  void _notificationRoute(NotificationBody notificationBody){
    if (!Get.find<AuthController>().isLoggedIn()) {
      if (Get.find<SplashController>().isShowOnboardingScreen()) {
        Get.offNamed(RouteHelper.onBoardScreen);
      } else {
        Get.offNamed(RouteHelper.getSignInRoute('LogIn'));
      }
      return;
    }

    // Do not block notification deep-links on full profile hydration.
    unawaited(
      Get.find<UserProfileController>().getProviderInfo().catchError((Object e, StackTrace stack) {
        ErrorLogger.record(e, stack, reason: 'splash notification getProviderInfo');
        return false;
      }),
    );

    String notificationType = notificationBody.notificationType??"";

    switch(notificationType) {

      case "chatting": {
        final channelId = notificationBody.channelId?.trim() ?? '';
        if (channelId.isNotEmpty) {
          Get.offNamed(RouteHelper.getInitialRoute());
          Future.delayed(const Duration(milliseconds: 600), () {
            NotificationHelper.openChatFromNotification(
              notificationBody,
              popExistingChatRoutes: false,
            );
          });
        } else {
          Get.offNamed(RouteHelper.getInboxScreenRoute(fromNotification: "fromNotification"));
        }
      } break;

      case "booking": {
        if (notificationBody.bookingId != null && notificationBody.bookingId != "") {
          Get.offNamed(RouteHelper.getInitialRoute());
          Future.delayed(const Duration(milliseconds: 600), () {
            if (notificationBody.bookingType == "repeat" &&
                notificationBody.repeatBookingType == "single") {
              Get.toNamed(
                RouteHelper.getBookingDetailsRoute(
                  subBookingId: notificationBody.bookingId,
                  fromPage: "fromNotification",
                ),
              );
            } else if (notificationBody.bookingType == "repeat" &&
                notificationBody.repeatBookingType != "single") {
              Get.toNamed(
                RouteHelper.getRepeatBookingDetailsRoute(
                  bookingId: notificationBody.bookingId,
                  fromPage: "fromNotification",
                ),
              );
            } else {
              Get.toNamed(
                RouteHelper.getBookingDetailsRoute(
                  bookingId: notificationBody.bookingId,
                  fromPage: "fromNotification",
                ),
              );
            }
          });
        } else {
          Get.offNamed(RouteHelper.getInitialRoute());
        }
      } break;

      case "bidding": {
        if( notificationBody.postId!=null && notificationBody.postId!=""){
          Get.offAll(()=>const CustomerRequestListScreen());
        }else{
          Get.offNamed(RouteHelper.getInitialRoute());
        }
      } break;

      case "privacy_policy": {
        Get.toNamed(RouteHelper.getHtmlRoute(HtmlType.privacyPolicy.value));
      } break;

      case "terms_and_conditions": {
        Get.toNamed(RouteHelper.getHtmlRoute(HtmlType.termsAndCondition.value));
      } break;

      case "suspend": {
        Get.offAllNamed(RouteHelper.getInitialRoute());
      } break;

      case "withdraw": {
        Get.toNamed(RouteHelper.getTransactionListRoute(fromPage: "fromNotification"));
      } break;

      case "admin_pay": {
        Get.offAllNamed(RouteHelper.getInitialRoute());
      } break;
      case "maintenance": {
        Get.offAllNamed(RouteHelper.getInitialRoute());
      } break;
      case "advertisement": {
        Get.toNamed(RouteHelper.getAdvertisementDetailsScreen(advertisementId: notificationBody.advertisementId, fromNotification: "fromNotification"));
      } break;

      case "review": {
        Get.offNamed(RouteHelper.getInitialRoute());
        Future.delayed(const Duration(milliseconds: 600), () {
          NotificationHelper.openReviewNotificationTarget();
        });
      } break;

      case "open_request": {
        Get.offNamed(RouteHelper.getInitialRoute());
        Future.delayed(const Duration(milliseconds: 600), () {
          NotificationHelper.showOpenRequestNotificationDialog(notificationBody);
        });
      } break;

      case "incoming_call":
      case "call_accepted":
      case "call_declined":
      case "call_cancelled":
      case "call_missed":
      case "call_ended": {
        Get.offAllNamed(RouteHelper.getInitialRoute());
        Future.delayed(const Duration(milliseconds: 600), () async {
          if (Get.isRegistered<InAppCallController>()) {
            await Get.find<InAppCallController>().handlePushData(notificationBody.toJson());
          }
        });
      } break;

      default: {
        Get.toNamed(RouteHelper.getNotificationRoute(fromPage: "notification"));
      } break;
    }
  }
}
