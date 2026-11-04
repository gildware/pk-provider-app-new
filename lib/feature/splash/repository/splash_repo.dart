import 'package:panun_kaergar_provider/common/enums/enums.dart';
import 'package:panun_kaergar_provider/common/model/api_response_model.dart';
import 'package:panun_kaergar_provider/common/repo/provider_cache_repo.dart';
import 'package:panun_kaergar_provider/util/app_constants.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:get/get_connect/http/src/response/response.dart';

class SplashRepo {
  final ProviderCacheRepo cacheRepo;
  final SharedPreferences sharedPreferences;
  final ApiClient apiClient;

  SplashRepo({
    required this.sharedPreferences,
    required this.apiClient,
    required this.cacheRepo,
  });

  Future<ApiResponseModel<Response>> getConfigData({required DataSourceEnum source}) {
    return cacheRepo.fetchData(AppConstants.configUri, source: source);
  }

  Future<bool> initSharedData() async {
    if (!sharedPreferences.containsKey(AppConstants.theme)) {
      await sharedPreferences.setBool(AppConstants.theme, false);
    }
    if (!sharedPreferences.containsKey(AppConstants.countryCode)) {
      await sharedPreferences.setString(
        AppConstants.countryCode,
        AppConstants.languages[0].countryCode!,
      );
    }
    if (!sharedPreferences.containsKey(AppConstants.languageCode)) {
      await sharedPreferences.setString(
        AppConstants.languageCode,
        AppConstants.languages[0].languageCode!,
      );
    }
    if (!sharedPreferences.containsKey(AppConstants.notification)) {
      await sharedPreferences.setBool(AppConstants.notification, true);
    }
    if (!sharedPreferences.containsKey(AppConstants.notificationCount)) {
      await sharedPreferences.setInt(AppConstants.notificationCount, 0);
    }
    if (!sharedPreferences.containsKey(AppConstants.initialLanguage)) {
      await sharedPreferences.setBool(AppConstants.initialLanguage, AppConstants.enableLanguageSelection);
    }
    if (!AppConstants.enableLanguageSelection) {
      await sharedPreferences.setBool(AppConstants.initialLanguage, false);
      await sharedPreferences.setString(AppConstants.languageCode, AppConstants.languages[0].languageCode!);
      await sharedPreferences.setString(AppConstants.countryCode, AppConstants.languages[0].countryCode!);
    }
    if (!sharedPreferences.containsKey(AppConstants.onboardingScreen)) {
      await sharedPreferences.setBool(AppConstants.onboardingScreen, true);
    }

    return true;
  }

  Future<void> disableShowOnboardingScreen() async {
    await sharedPreferences.setBool(AppConstants.onboardingScreen, false);
  }

  bool isShowOnboardingScreen() {
    return sharedPreferences.getBool(AppConstants.onboardingScreen) ?? false;
  }

  bool showInitialLanguageScreen() {
    return sharedPreferences.getBool(AppConstants.initialLanguage) ?? false;
  }

  void disableShowInitialLanguageScreen() {
    sharedPreferences.setBool(AppConstants.initialLanguage, false);
  }

  Future<Response> updateLanguage() async {
    return apiClient.postData(AppConstants.changeLanguage, {});
  }
}
