import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:get/get.dart';

class BusinessReportFilteredWidget extends StatelessWidget {
  const BusinessReportFilteredWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return  GetBuilder<BusinessReportController>(builder: (businessReportController){
      return  Wrap(direction: Axis.horizontal, alignment:WrapAlignment.start,children: [

        if(businessReportController.selectedZoneName !=null) FilterRemoveItem(
          title: "${businessReportController.selectedZoneName}".tr,
          onTap: () async {
            businessReportController.removeFilteredItem(removeItem: "zone");
            await withLoaderDialog(() => loadData(businessReportController));
          },),

        if(businessReportController.selectedCategoryName !=null) FilterRemoveItem(
          title: "${businessReportController.selectedCategoryName}".tr,
          onTap: ()async {
            businessReportController.removeFilteredItem(removeItem: "category");
            await withLoaderDialog(() => loadData(businessReportController));
          },),

        if(businessReportController.selectedSubcategoryName !=null) FilterRemoveItem(
          title: "${businessReportController.selectedSubcategoryName}".tr,
          onTap: ()async {
            businessReportController.removeFilteredItem(removeItem: "subCategory");
            await withLoaderDialog(() => loadData(businessReportController));
          },),


        if(businessReportController.dateRange !=null && businessReportController.dateRange != "custom_date" ) FilterRemoveItem(
          title: "${businessReportController.dateRange}".tr,
          onTap: ()async{
            businessReportController.removeFilteredItem(removeItem: "date_range");
            await withLoaderDialog(() => loadData(businessReportController));
          },),

        if(businessReportController.dateRange == "custom_date" && businessReportController.endDate !=null && businessReportController.startDate !=null)
          FilterRemoveItem(
            title: "${businessReportController.dateFormat.format(businessReportController.startDate!).toString()} "
                "- ${businessReportController.dateFormat.format(businessReportController.endDate!).toString()}",
            onTap: ()async {
              businessReportController.removeFilteredItem(removeItem: "date_range");
              await withLoaderDialog(() => loadData(businessReportController));
            },),

      ]);
    });
  }
}


Future<void> loadData(BusinessReportController controller) async {
  await controller.getBusinessReportEarningData(1, reload: true);
}



