import 'package:get/get.dart';

class Images {

  static String get logoLight => 'logo_light'.png;
  static String get logoDark => 'logo_dark'.png;
  static String get logo => Get.isDarkMode ? logoDark : logoLight;
  static String get logoSmallLight => 'logo_small_light'.png;
  static String get logoSmallDark => 'logo_small_dark'.png;
  static String get headerLogo => Get.isDarkMode ? logoSmallDark : logoSmallLight;
  static String get loginHero => 'login_hero'.png;
  static String get loginHeroCompact => 'login_hero_compact'.png;
  static String get homeServicesHero => 'home_services_hero'.png;
  static String get appbarLogo => 'appbar_logo'.png;

  static String get placeholderLight => 'placeholder_light'.png;
  static String get placeholderDark => 'placeholder_dark'.png;
  static String get placeholder => Get.isDarkMode ? placeholderDark : placeholderLight;

  static String get categoryPlaceholderLight => 'placeholder_category_light'.png;
  static String get categoryPlaceholderDark => 'placeholder_category_dark'.png;
  static String get categoryPlaceholder =>
      Get.isDarkMode ? categoryPlaceholderDark : categoryPlaceholderLight;
  static String get servicePlaceholder => categoryPlaceholder;

  static String get businessPagePlaceholderLight => placeholderLight;
  static String get businessPagePlaceholder =>
      Get.isDarkMode ? placeholderDark : businessPagePlaceholderLight;

  static String get userPlaceHolderLight => 'user_placeholder_light'.png;
  static String get userPlaceHolderDark => 'user_placeholder_dark'.png;
  static String get userPlaceHolder =>
      Get.isDarkMode ? userPlaceHolderDark : userPlaceHolderLight;

  static String get adminPlaceHolderLight => 'admin_placeholder_light'.png;
  static String get adminPlaceHolderDark => 'admin_placeholder_dark'.png;
  static String get adminPlaceHolder =>
      Get.isDarkMode ? adminPlaceHolderDark : adminPlaceHolderLight;

  static String get videoPlaceholderLight => 'video_placeholder_light'.png;
  static String get videoPlaceholderDark => 'video_placeholder_dark'.png;
  static String get videoPlaceholder =>
      Get.isDarkMode ? videoPlaceholderDark : videoPlaceholderLight;

  /// Resolves any placeholder asset (media, user, admin, video) for the active theme.
  static String resolvePlaceholder([String? asset]) {
    final resolved = (asset == null || asset.isEmpty) ? placeholder : asset;

    if (_isVideoPlaceholder(resolved)) {
      return videoPlaceholder;
    }
    if (_isAdminPlaceholder(resolved)) {
      return adminPlaceHolder;
    }
    if (_isUserPlaceholder(resolved)) {
      return userPlaceHolder;
    }

    if (!Get.isDarkMode) {
      return _resolveLightMediaPlaceholder(resolved);
    }
    return _resolveDarkMediaPlaceholder(resolved);
  }

  static bool _isVideoPlaceholder(String asset) {
    return asset == videoPlaceholderLight ||
        asset == videoPlaceholderDark ||
        asset.contains('video_placeholder');
  }

  static bool _isUserPlaceholder(String asset) {
    return asset == userPlaceHolderLight ||
        asset == userPlaceHolderDark ||
        asset.endsWith('/user_placeholder.png') ||
        asset.contains('user_placeholder');
  }

  static bool _isAdminPlaceholder(String asset) {
    return asset == adminPlaceHolderLight ||
        asset == adminPlaceHolderDark ||
        asset.endsWith('/admin_placeholder.png') ||
        asset.contains('admin_placeholder');
  }

  static String _resolveLightMediaPlaceholder(String asset) {
    if (_isLegacyDarkPlaceholder(asset) || asset == categoryPlaceholderDark) {
      return categoryPlaceholderLight;
    }
    if (_isLegacyLightBannerPlaceholder(asset)) {
      return placeholderLight;
    }
    return asset;
  }

  static String _resolveDarkMediaPlaceholder(String asset) {
    if (_isLegacyLightBannerPlaceholder(asset) ||
        asset == placeholderLight ||
        asset == businessPagePlaceholderLight ||
        asset.endsWith('/business_page_placeholder.png')) {
      return placeholderDark;
    }
    if (_isLegacyDarkPlaceholder(asset) || asset == categoryPlaceholderLight) {
      return categoryPlaceholderDark;
    }
    return asset;
  }

  static bool _isLegacyLightBannerPlaceholder(String asset) {
    return asset.endsWith('/placeholder.jpg');
  }

  static bool _isLegacyDarkPlaceholder(String asset) {
    return asset.endsWith('/placeholder.png') &&
        !asset.contains('category') &&
        !asset.contains('admin') &&
        !asset.contains('user') &&
        !asset.contains('business') &&
        !asset.contains('video');
  }

  static String get dashboard => 'dashboard'.png;
  static String get requests => 'requests'.png;
  static String get openJobs => 'open_jobs_icon'.png;
  static String get service => 'services'.png;
  static String get topCardService => 'dashboard_subscribed_services'.png;
  static String get us => 'us'.png;
  static String get ar => 'arabic'.png;
  static String get bn => 'bangladesh'.png;
  static String get india => 'india'.png;
  static String get mySubscriptions  => 'my_subscription'.png;
  static String get aboutUs  => 'about_us'.png;
  static String get logout  => 'logout'.png;
  static String get noInternet => 'no_internet'.png;
  static String get starIcon=> 'star_icon'.png;
  static String get booking => 'booking'.png;
  static String get earning => 'dashboard_total_earning'.png;
  static String get dashboardMonthEarning => 'dashboard_month_earning'.png;
  static String get dashboardBookingServed => 'dashboard_booking_served'.png;
  static String get serviceMan => 'service_man'.png;
  static String get file=> 'file_icon'.png;
  static String get sendMessage=> 'send_message_icon'.png;
  static String get chatImage => 'chat_image'.png;
  static String get iconCalendar => 'icon_calender'.png;
  static String get iconLocation => 'location'.png;
  static String get dashboardEarning => 'dashboard_earning'.png;
  static String get dashboardProfile => 'dashboard_profile'.png;
  static String get servicemanImage => 'service_man_image'.png;
  static String get servicemanEdit => 'servicemanEdit'.png;
  static String get servicemanDelete => 'servicemanDelete'.png;
  static String get termsConditionIcon => 'termsCondition'.png;
  static String get profileIcon => 'profile_icon'.png;
  static String get privacyPolicyIcon => 'privacyPolicy'.png;
  static String get forgetPassword => 'forgetPassword'.png;
  static String get noData => 'no_data'.png;
  static String get editIcon => 'edit_icon'.png;
  static String get emptyNotification => 'empty_notification'.png;
  static String get refund => 'refund'.png;
  static String get cancellation => 'cancellation'.png;
  static String get transaction => 'transaction'.png;
  static String get noTransaction => 'no_transaction'.png;
  static String get help => 'help'.png;
  static String get commission => 'commission'.png;
  static String get bankInformation => 'bank-information'.png;
  static String get accountInformation => 'account-information'.png;
  static String get businessInformation => 'business-information'.png;
  static String get profileInformation => 'profile-information'.png;
  static String get schedule => 'schedule'.png;
  static String get more => 'moree'.png;
  static String get emptyReview => 'empty_review'.png;
  static String get update => 'update'.png;
  static String get maintenance => 'maintenance'.png;
  static String get translate => 'select_language'.png;
  static String get editPen => 'edit_pen'.png;
  static String get settings=> 'settings'.png;
  static String get arrowButton => 'arrow_button'.png;
  static String get calender => 'calender'.png;
  static String get reportExpense1 => 'report_expense1'.png;
  static String get reportExpense2 => 'report_expense2'.png;
  static String get reportExpense3 => 'report_expense3'.png;
  static String get reportExpense4 => 'report_expense4'.png;
  static String get reportEarning1 => 'report_earning1'.png;
  static String get reportEarning2 => 'report_earning2'.png;
  static String get reportEarning3 => 'report_earning3'.png;
  static String get reportOverview1 => 'report_earning1'.png;
  static String get reportOverview2 => 'report_overview2'.png;
  static String get reportOverview3 => 'report_overview3'.png;
  static String get bookingReport1 => 'booking_report1'.png;
  static String get bookingReport2 => 'booking_report2'.png;
  static String get reviewIcon => 'review_icon'.png;
  static String get promotionalCostIcon => 'promotional_cost'.png;
  static String get suggestServiceIcon => 'suggest_service_icon'.png;
  static String get approvedStatusIcon => 'approved_status_icon'.png;
  static String get pickPointLocation => 'map_marker'.png;
  static String get ignore => 'ignore'.png;
  static String get walletSmall => 'wallet_small'.png;
  static String get createPostIconWithoutDot => 'create_post_icon_1'.png;
  static String get createPostIconWithRedDot => 'create_post_icon'.png;
  static String get customPostIcon => 'custom_post_icon'.png;
  static String get calenderOutline => 'calender_outline'.png;
  static String get marker => 'marker'.png;
  static String get alertIcon => 'alert_icon'.png;
  static String get crossIcon => 'cross_icon'.png;
  static String get warning => 'warning'.png;
  static String get businessSettings => 'business_settings'.png;
  static String get noResults => 'no-results'.png;
  static String get customCalender => 'custom_calender'.png;
  static String get emptyConversation => 'empty_conversation'.png;
  static String get commissionIcon => 'commission_icon'.png;
  static String get promotionIcon => 'promotion_icon'.png;
  static String get cancelIcon => 'cancel_icon'.png;
  static String get fileIcon => 'file'.png;
  static String get personProfileIcon => 'person_image'.png;
  static String get welcomeIcon => 'welcome_icon'.png;
  static String get onBoardingTop => 'onboard_top'.png;
  static String get onBoardingTopTwo => 'onboard_top_2'.png;
  static String get onBoardingBottomThree => 'onboard_bottom_three'.png;
  static String get onBoardTopOne => 'onboard_top_one'.png;
  static String get onBoardTopTwo => 'onboard_top_two'.png;
  static String get upload => 'upload'.png;
  static String get imageIcon => 'image'.png;
  static String get sendIcon => 'send_icon'.png;
  static String get settingsLoading => 'settings_loading'.png;
  static String get customPost => 'custom_post'.png;
  static String get myBids => 'my_bids'.png;
  static String get note => 'note_icon'.png;
  static String get othersNoData => 'others_no_data'.png;
  static String get settingsIcon => 'settings_icon'.png;
  static String get noServicemanIcon => 'no_serviceman_icon'.png;
  static String get recentActivityList => 'recent_activity_list'.png;
  static String get recentActivityGraph => 'recent_activity_graph'.png;
  static String get dashboardAdsIcon => 'dashboard_highlight_ads'.png;
  static String get adsRoundShape => 'ads_round_shape'.png;
  static String get adsCurveShape => 'ads_curve_shape'.png;
  static String get adsType => 'ads_type'.png;
  static String get paymentStatus => 'payment_status'.png;
  static String get menuAdvertisement => 'menu_advertisement'.png;
  static String get emptyAdvertisementIcon => 'empty_advertisement_icon'.png;
  static String get addAdvertisementDialogIcon => 'add_advertisement_dialog_icon'.png;
  static String get addAdvertisementSuccessfulIcon => 'add_advertisement_successful_icon'.png;
  static String get subscriptionIcon => 'subscription_icon'.png;
  static String get businessPlanIcon => 'business_plan'.png;
  static String get nextBillingIcon => 'next_bill'.png;
  static String get totalBillingIcon => 'total_bill'.png;
  static String get numberUsersIcon => 'number_user'.png;

  static String get cancelDialogIcon => 'cancel_dialog_icon'.png;
  static String get cautionDialogIcon => 'caution_dialog_icon'.png;
  static String get deleteDialogIcon => 'delete_dialog_icon'.png;
  static String get pauseDialogIcon => 'pause_dialog_icon'.png;
  static String get resumeDialogIcon => 'resume_dialog_icon'.png;
  static String get shiftIcon => 'shift_icon'.png;
  static String get trial => 'trial'.png;
  static String get notificationSetup => 'notification_setup'.png;
  static String get otp => 'otp'.png;
  static String get helpIcon => 'help_icon'.png;
  static String get helpSupportImage => 'help_and_support'.png;
  static String get supportPhoneIcon => 'support_phone_icon'.png;
  static String get supportWhatsappIcon => 'support_whatsapp_icon'.png;
  static String get supportEmailIcon => 'support_email_icon'.png;
  static String get phoneIconBlue => 'phone_icon_blue'.png;
  static String get phoneIconWhite => 'phone_icon_white'.png;
  static String get mailIconWhite => 'mail_icon_white'.png;
  static String get mailIconBlue => 'mail_icon_blue'.png;
  static String get noSubscriptionFoundImage => 'no_subscription_found'.png;
  static String get reportFilterIcon => 'report_filter_icon'.png;
  static String get notificationIcon => 'notification_icon'.png;
  static String get messageIcon => 'message_icon'.png;
  static String get userBlock => 'user_block'.png;
  static String get tutorialIcon => 'tutorial_icon'.png;

  static String get paymentInfoIcon => 'payment_info_icon'.png;
  static String get emptyPaymentInfo => 'empty_payment_info'.png;
  static String get deleteIcon => 'delete_icon'.png;
  static String get statusEnableIcon => 'status_enable_icon'.png;


  static String get allIcon => 'all_icon'.png;
  static String get approvedIcon => 'approved_icon'.png;
  static String get deniedIcon => 'denied_icon'.png;
  static String get expiredIcon => 'expired_icon'.png;
  static String get pendingIcon => 'pending_icon'.png;
  static String get runningIcon => 'running_icon'.png;
  static String get pausedIcon => 'pause'.png;
  static String get switchIcon => 'switch_icon'.png;
  static String get othersPageIcon => 'others_page'.png;

}
extension on String {
  String get png => 'assets/images/$this.png';
}
