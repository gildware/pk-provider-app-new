import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:get/get.dart';

class ServiceListView extends StatelessWidget {
  final List<ServiceModel> serviceList;
  const ServiceListView({super.key, required this.serviceList});

  @override
  Widget build(BuildContext context) {
    return serviceList.isNotEmpty? Expanded(
      child: GridView.builder(
        padding: EdgeInsets.zero,
        itemCount: serviceList.length,
        itemBuilder: (context, index) => ServiceItem(service: serviceList[index]),
        gridDelegate: ServiceCardLayout.gridDelegate(context),
        physics: const BouncingScrollPhysics(),
      ),
    ) : Expanded(
      child: Padding(
        padding:  EdgeInsets.only(bottom: Get.height *.1),
        child: NoDataScreen(
        text: 'no_service_available'.tr,
        type: NoDataType.service,
        ),
      ),
    );
  }
}
