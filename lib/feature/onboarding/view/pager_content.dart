import 'package:panun_kaergar_provider/helper/get_di.dart' as di;
import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:get/get.dart';

const Color _onboardingBg = Color(0xfff2f5f9);
const double _contentPadding = 28;

class PagerContent extends StatelessWidget {
  const PagerContent({
    super.key,
    required this.image,
    required this.text,
    required this.subText,
  });

  final String image;
  final String text;
  final String subText;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return ColoredBox(
      color: _onboardingBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: _contentPadding),
            child: Column(
              children: [
                Text(
                  text,
                  textAlign: TextAlign.center,
                  style: robotoBold.copyWith(
                    color: primary,
                    fontSize: Dimensions.fontSizeOverLarge,
                    height: 1.25,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  subText,
                  textAlign: TextAlign.center,
                  style: robotoRegular.copyWith(
                    color: primary.withValues(alpha: 0.72),
                    fontSize: Dimensions.fontSizeLarge,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Image.asset(
                image,
                fit: BoxFit.contain,
                alignment: Alignment.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

void finishProviderOnboarding() {
  if (Get.isRegistered<SharedPreferences>()) {
    Get.find<SharedPreferences>().setBool(AppConstants.onboardingScreen, false);
  } else if (Get.isRegistered<SplashController>()) {
    Get.find<SplashController>().disableShowOnboardingScreen();
  } else if (Get.isRegistered<SplashRepo>()) {
    Get.find<SplashRepo>().disableShowOnboardingScreen();
  }

  di.ensureCoreAuthDependencies();
  Get.off(() => const SignInScreen(exitFromApp: false));
}
