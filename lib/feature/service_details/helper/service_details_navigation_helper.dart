import 'package:panun_kaergar_provider/feature/service_details/controller/service_details_controller.dart';
import 'package:panun_kaergar_provider/feature/service_details/model/service_details_model.dart';
import 'package:panun_kaergar_provider/feature/service_details/view/service_details_screen.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:get/get.dart';

class ServiceDetailsNavigationHelper {
  static void open({
    required String serviceId,
    required Discount discount,
    ServiceModel? previewService,
  }) {
    final id = serviceId.trim();
    if (id.isEmpty) {
      return;
    }

    if (previewService != null && Get.isRegistered<ServiceDetailsController>()) {
      Get.find<ServiceDetailsController>().seedServicePreview(id, previewService);
    }

    if (Get.isRegistered<ServiceDetailsController>()) {
      Get.find<ServiceDetailsController>().prefetchServiceDetails(id);
    }

    Get.to(() => ServiceDetailsScreen(serviceId: id, discount: discount));
  }
}
