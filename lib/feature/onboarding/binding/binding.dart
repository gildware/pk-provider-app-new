import 'package:panun_kaergar_provider/feature/onboarding/controller/on_board_pager_controller.dart';
import 'package:panun_kaergar_provider/helper/get_di.dart' as di;
import 'package:get/get.dart';

class OnBoardBinding extends Bindings {
  @override
  void dependencies() {
    di.ensureCoreAuthDependencies();
    Get.lazyPut(() => OnBoardController());
  }
}
