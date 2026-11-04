import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:get/get.dart';

class OnBoardController extends GetxController implements GetxService {
  int pageIndex = 0;
  final PageController pageController = PageController();

  List<Map<String, String>> onBoardPagerData = [
    {
      'text': 'provider_on_boarding_1_title'.tr,
      'subTitle': 'provider_on_boarding_data_1'.tr,
      'image': 'assets/images/onboarding_one.png',
    },
    {
      'text': 'provider_on_boarding_2_title'.tr,
      'subTitle': 'provider_on_boarding_data_2'.tr,
      'image': 'assets/images/onboarding_two.png',
    },
    {
      'text': 'provider_on_boarding_3_title'.tr,
      'subTitle': 'provider_on_boarding_data_3'.tr,
      'image': 'assets/images/onboarding_three.png',
    },
  ];

  void onPageChanged(int index) {
    pageIndex = index;
    update();
  }
}
