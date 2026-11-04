import 'dart:convert';
import 'package:panun_kaergar_provider/feature/payement_information/controller/payment_info_controller.dart';
import 'package:panun_kaergar_provider/feature/payement_information/repository/payment_info_repo.dart';
import 'package:panun_kaergar_provider/feature/payments/controller/payments_controller.dart';
import 'package:panun_kaergar_provider/feature/payments/repo/payments_repo.dart';
import 'package:panun_kaergar_provider/feature/settings/business/controller/company_identity_controller.dart';
import 'package:panun_kaergar_provider/feature/settings/business/controller/identity_controller.dart';
import 'package:panun_kaergar_provider/feature/tutorial/controller/tutorial_controller.dart';
import 'package:panun_kaergar_provider/feature/tutorial/repo/tutorial_repo.dart';
import 'package:panun_kaergar_provider/feature/booking_requests/controller/calendar_controller.dart';
import 'package:panun_kaergar_provider/feature/booking_requests/controller/calender_order_filter_controller.dart';
import 'package:panun_kaergar_provider/common/repo/provider_cache_repo.dart';
import 'package:panun_kaergar_provider/feature/dashboard/repo/dashboard_bundle_repo.dart';
import 'package:panun_kaergar_provider/helper/booking_alert_watcher.dart';
import 'package:panun_kaergar_provider/helper/inbox_notification_watcher.dart';
import 'package:panun_kaergar_provider/helper/connectivity_watcher.dart';
import 'package:panun_kaergar_provider/helper/push_token_sync_watcher.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:get/get.dart';


/// Re-registers open-request (hunting board) dependencies after hot reload.
void ensureOpenRequestDependencies() {
  if (!Get.isRegistered<OpenRequestRepo>()) {
    Get.lazyPut(() => OpenRequestRepo(apiClient: Get.find()), fenix: true);
  }
  if (!Get.isRegistered<OpenRequestController>()) {
    Get.lazyPut(
      () => OpenRequestController(openRequestRepo: Get.find()),
      fenix: true,
    );
  }
}

/// Re-registers booking request dependencies after hot reload (init() does not re-run).
void ensureBookingRequestDependencies() {
  if (!Get.isRegistered<BookingRequestRepo>()) {
    Get.lazyPut(() => BookingRequestRepo(apiClient: Get.find()), fenix: true);
  }
  if (!Get.isRegistered<BookingRequestController>()) {
    Get.lazyPut(
      () => BookingRequestController(bookingRequestRepo: Get.find()),
      fenix: true,
    );
  }
  if (!Get.isRegistered<BookingCalendarController>()) {
    Get.lazyPut(
      () => BookingCalendarController(bookingRequestRepo: Get.find()),
      fenix: true,
    );
  }
}

/// Re-registers core auth/splash dependencies after route resets or hot reload.
void ensureCoreAuthDependencies() {
  if (!Get.isRegistered<SharedPreferences>()) {
    return;
  }

  final sharedPreferences = Get.find<SharedPreferences>();

  if (!Get.isRegistered<ApiClient>()) {
    Get.lazyPut(
      () => ApiClient(appBaseUrl: AppConstants.baseUrl, sharedPreferences: sharedPreferences),
      fenix: true,
    );
  }
  if (!Get.isRegistered<ProviderCacheRepo>()) {
    Get.lazyPut(
      () => ProviderCacheRepo(apiClient: Get.find(), sharedPreferences: sharedPreferences),
      fenix: true,
    );
  }
  if (!Get.isRegistered<SplashRepo>()) {
    Get.lazyPut(
      () => SplashRepo(sharedPreferences: sharedPreferences, apiClient: Get.find(), cacheRepo: Get.find()),
      fenix: true,
    );
  }
  if (!Get.isRegistered<SplashController>()) {
    Get.lazyPut(() => SplashController(splashRepo: Get.find()), fenix: true);
  }
  if (!Get.isRegistered<AuthRepo>()) {
    Get.lazyPut(
      () => AuthRepo(apiClient: Get.find(), sharedPreferences: sharedPreferences),
      fenix: true,
    );
  }
  if (!Get.isRegistered<AuthController>()) {
    Get.lazyPut(() => AuthController(authRepo: Get.find()), fenix: true);
  }
}

/// Re-registers reporting dependencies after hot reload (init() does not re-run).
void ensureReportDependencies() {
  if (!Get.isRegistered<ReportRepo>()) {
    Get.lazyPut(() => ReportRepo(apiClient: Get.find()), fenix: true);
  }
  if (!Get.isRegistered<BusinessReportController>()) {
    Get.lazyPut(
      () => BusinessReportController(reportRepo: Get.find<ReportRepo>()),
      fenix: true,
    );
  }
  if (!Get.isRegistered<BookingReportController>()) {
    Get.lazyPut(
      () => BookingReportController(reportRepo: Get.find<ReportRepo>()),
      fenix: true,
    );
  }
}

Future<Map<String, Map<String, String>>> init() async{

  /// Core
  final sharedPreferences = await SharedPreferences.getInstance();
  Get.lazyPut(() => sharedPreferences);
  await SecureTokenStorage.preload(sharedPreferences);
  await ApiUrlHelper.invalidateStaleCacheIfNeeded(sharedPreferences);
  Get.lazyPut(() => ApiClient(appBaseUrl: AppConstants.baseUrl, sharedPreferences: Get.find()), fenix: true);
  ApiUrlHelper.logResolvedBaseUrlForDebug();


  /// Repository
  Get.lazyPut(() => PostRepo(apiClient: Get.find()));
  Get.lazyPut(() => ConversationRepo(apiClient: Get.find()));
  Get.lazyPut(() => SuggestServiceRepo(apiClient: Get.find()));
  Get.lazyPut(() => ReviewRepo(apiClient: Get.find(), sharedPreferences: Get.find()));
  Get.lazyPut(() => CustomerReviewRepo(apiClient: Get.find()));
  Get.lazyPut(() => ProviderCacheRepo(apiClient: Get.find(), sharedPreferences: Get.find()), fenix: true);
  Get.lazyPut(() => DashboardBundleRepo(apiClient: Get.find(), sharedPreferences: Get.find()));
  Get.lazyPut(() => SplashRepo(sharedPreferences: Get.find(), apiClient: Get.find(), cacheRepo: Get.find()), fenix: true);
  Get.lazyPut(() => NotificationRepo(apiClient: Get.find(), sharedPreferences: Get.find()));
  Get.lazyPut(() => AuthRepo(apiClient: Get.find(), sharedPreferences: Get.find()), fenix: true);
  Get.lazyPut(() => LocationRepo(apiClient: Get.find(),sharedPreferences: Get.find()));
  Get.lazyPut(() => DashBoardRepo(apiClient: Get.find(),sharedPreferences: Get.find()));
  Get.lazyPut(() => ServicemanRepo(apiClient: Get.find()));
  Get.lazyPut(() => BookingDetailsRepo(apiClient: Get.find()));
  Get.lazyPut(() => ReportRepo(apiClient: Get.find()), fenix: true);
  Get.lazyPut(() => UserRepo(Get.find(), apiClient: Get.find()));
  Get.lazyPut(() => BookingRequestRepo(apiClient: Get.find()), fenix: true);
  Get.lazyPut(() => OpenRequestRepo(apiClient: Get.find()), fenix: true);
  Get.lazyPut(() => AdvertisementRepo(apiClient: Get.find()));
  Get.lazyPut(() => ShowcaseRepo(apiClient: Get.find()));
  Get.lazyPut(() => QuestionnaireRepo(apiClient: Get.find(), sharedPreferences: Get.find()));
  Get.lazyPut(() => AgreementRepo(apiClient: Get.find()));
  Get.lazyPut(() => SubscriptionRepo(apiClient: Get.find(), sharedPreferences: Get.find()));
  Get.lazyPut(() => BusinessSettingRepo(apiClient: Get.find()));
  Get.lazyPut(() => NotificationSetupRepo(apiClient: Get.find()));
  Get.lazyPut(() => TransactionRepo(apiClient: Get.find()));
  Get.lazyPut(() => HtmlRepository(apiClient: Get.find(), sharedPreferences: Get.find()));
  Get.lazyPut(() => BankInfoRepo(apiClient: Get.find(), sharedPreferences: Get.find()));
  Get.lazyPut(() => ServiceDetailsRepo(apiClient: Get.find(), sharedPreferences: Get.find()));
  Get.lazyPut(() => TutorialRepo(apiClient: Get.find()));
  Get.lazyPut(() => PaymentInfoRepo(apiClient: Get.find()));
  Get.lazyPut(() => PaymentsRepo(apiClient: Get.find()));


  /// Controller
  Get.lazyPut(() => ThemeController(sharedPreferences: Get.find()));
  Get.lazyPut(() => ReviewController(reviewRepo: Get.find()));
  Get.lazyPut(
    () => CustomerReviewController(customerReviewRepo: Get.find<CustomerReviewRepo>()),
    fenix: true,
  );
  Get.lazyPut(() => SplashController(splashRepo: Get.find()), fenix: true);
  Get.lazyPut(() => AuthController(authRepo: Get.find()), fenix: true);
  Get.lazyPut(() => PostController(postRepo: Get.find()));
  Get.lazyPut(() => LocationController(locationRepo: Get.find()));
  Get.lazyPut(() => UserProfileController( userRepo: Get.find()));
  Get.lazyPut(() => DashboardController(dashBoardRepo: Get.find()));
  Get.lazyPut(() => BookingReportController(reportRepo: Get.find()), fenix: true);
  Get.lazyPut(() => BusinessReportController(reportRepo: Get.find()), fenix: true);
  Get.lazyPut(() => ServiceCategoryController(serviceRepo:ServiceRepo(apiClient: Get.find())));
  Get.lazyPut(() => TransactionController(transactionRepo: Get.find()));
  Get.lazyPut(() => BookingDetailsController(bookingDetailsRepo: BookingDetailsRepo(apiClient: Get.find())));
  Get.lazyPut(() => BookingRequestController(bookingRequestRepo: Get.find()), fenix: true);
  Get.lazyPut(() => OpenRequestController(openRequestRepo: Get.find()), fenix: true);
  Get.lazyPut(() => AdvertisementController(advertisementRepo: Get.find()));
  Get.lazyPut(() => ShowcaseController(showcaseRepo: Get.find()));
  Get.lazyPut(() => QuestionnaireController(questionnaireRepo: Get.find()), fenix: true);
  Get.lazyPut(() => AgreementController(agreementRepo: Get.find()), fenix: true);
  Get.lazyPut(() => ServicemanDetailsController(servicemanRepo: Get.find()));
  Get.lazyPut(() => ConversationController(conversationRepo: Get.find()));
  Get.put(InAppCallController(inAppCallRepo: InAppCallRepo(apiClient: Get.find())), permanent: true);
  Get.lazyPut(() => SuggestServiceController(suggestServiceRepo: Get.find()));
  Get.lazyPut(() => NotificationController(notificationRepo: Get.find()));
  Get.lazyPut(() => BusinessSubscriptionController(subscriptionRepo: SubscriptionRepo(apiClient: Get.find(), sharedPreferences: Get.find())));
  Get.lazyPut(() => BusinessSettingController(businessSettingRepo: Get.find()));
  Get.lazyPut(() => NotificationSetupController(notificationSetupRepo: Get.find()));
  Get.lazyPut(() => LocalizationController(apiClient: Get.find(),sharedPreferences: Get.find()));
  Get.lazyPut(() => BookingEditController(serviceRepo: ServiceRepo(apiClient: Get.find()), bookingDetailsRepo: BookingDetailsRepo(apiClient: Get.find())));
  Get.lazyPut(() => SubcategorySubscriptionController(subscriptionRepo:SubscriptionRepo(apiClient: Get.find(), sharedPreferences: Get.find())));
  Get.lazyPut(() => HtmlViewController(htmlRepository: Get.find()));
  Get.lazyPut(() => BankInfoController(bankInfoRepo: Get.find()));
  Get.lazyPut(() => ServicemanSetupController(servicemanRepo: Get.find()));
  Get.lazyPut(() => ServiceDetailsController(serviceDetailsRepo: Get.find()));
  Get.lazyPut(() => ServiceDetailsTabController());
  Get.lazyPut(() => TutorialController(tutorialRepo: Get.find()));
  Get.lazyPut(() => IdentityController());
  Get.lazyPut(() => CompanyIdentityController());
  Get.lazyPut(() => PaymentInfoController(paymentInfoRepo: Get.find()));
  Get.lazyPut(() => PaymentsController(paymentsRepo: Get.find()));
  Get.lazyPut(() => BookingCalendarController(bookingRequestRepo: Get.find()), fenix: true);
  Get.lazyPut(() => CalenderOrderFilterController());

  Get.put(BookingAlertWatcher(), permanent: true);
  Get.put(InboxNotificationWatcher(), permanent: true);
  Get.put(ConnectivityWatcher(), permanent: true);
  Get.put(PushTokenSyncWatcher(), permanent: true);



  Map<String, Map<String, String>> languages = {};
  for(LanguageModel languageModel in AppConstants.languages) {
    String jsonStringValues =  await rootBundle.loadString('assets/language/${languageModel.languageCode}.json');
    Map<String, dynamic> mappedJson = json.decode(jsonStringValues);
    Map<String, String> jsonValue = {};
    mappedJson.forEach((key, value) {
      jsonValue[key] = value.toString();
    });
    languages['${languageModel.languageCode}_${languageModel.countryCode}'] = jsonValue;
  }
  return languages;
}
