import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:panun_kaergar_provider/feature/suggest_service/widgets/suggest_service_item_view.dart';
import 'package:panun_kaergar_provider/feature/suggest_service/widgets/suggest_service_list_shimmer.dart';
import 'package:get/get.dart';

class SuggestedServiceListScreen extends StatefulWidget {
  const SuggestedServiceListScreen({super.key});

  @override
  State<SuggestedServiceListScreen> createState() => _SuggestedServiceListScreenState();
}

class _SuggestedServiceListScreenState extends State<SuggestedServiceListScreen> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<SuggestServiceController>(
      initState: (_) => runAfterFrame(() {
        Get.find<SuggestServiceController>().getSuggestedServiceList(1, reload: true);
      }),
      builder: (suggestServiceController) {
        if (suggestServiceController.suggestedServiceModel == null) {
          return Scaffold(
            appBar: CustomAppBar(title: 'service_request_list'.tr, centerTitle: true),
            body: const SuggestServiceListShimmer(),
          );
        }

        if (suggestServiceController.suggestedServiceList.isEmpty) {
          return const SuggestServiceScreen(forceAddMode: true);
        }

        return Scaffold(
          appBar: CustomAppBar(
            title: 'service_request_list'.tr,
            centerTitle: true,
            actionWidget: ResponsiveHelper.isDesktop(context)
                ? Padding(
                    padding: const EdgeInsets.only(right: Dimensions.paddingSizeDefault),
                    child: TextButton(
                      onPressed: openAddServiceScreen,
                      child: Text('request_new_service'.tr),
                    ),
                  )
                : null,
          ),
          floatingActionButton: SuggestServiceFloatingButton(
            onPressed: openAddServiceScreen,
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeExtraSmall),
                  child: Text(
                    '${'request'.tr} (${suggestServiceController.suggestedServiceList.length})',
                    style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
                  ),
                ),
                ListView.builder(
                  itemCount: suggestServiceController.suggestedServiceList.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    return SuggestServiceItemView(
                      suggestedService: suggestServiceController.suggestedServiceList[index],
                      index: index,
                    );
                  },
                ),
                SizedBox(height: ResponsiveHelper.isDesktop(context) ? 20 : 80),
              ],
            ),
          ),
        );
      },
    );
  }
}
