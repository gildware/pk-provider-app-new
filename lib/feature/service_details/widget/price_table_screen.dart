import 'package:demandium_provider/feature/service_details/widget/variation_detail_card.dart';
import 'package:demandium_provider/util/core_export.dart';
import 'package:get/get.dart';

class PriceTableScreen extends StatelessWidget {
  const PriceTableScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ServiceDetailsController>(
        builder: (serviceDetailsController) {
          return SliverToBoxAdapter(
            child: Container(
              color: Theme.of(context).cardColor,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: Dimensions.paddingSizeDefault,
                    vertical: Dimensions.paddingSizeSmall
                ),
                child: Column(children: [
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text("${serviceDetailsController.variantList.length}",
                      style: robotoBold.copyWith(
                          fontSize: Dimensions.fontSizeLarge,
                          color: context.adaptivePrimaryColor),
                    ),
                    const SizedBox(width: Dimensions.paddingSizeExtraSmall,),
                    Text('variant_available'.tr, style: robotoRegular.copyWith(
                        fontSize: Dimensions.fontSizeDefault,
                        color: Get.isDarkMode ? Theme.of(context).primaryColorLight : Colors.black
                    ),),
                  ],),
                  const SizedBox(height: Dimensions.paddingSizeDefault),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    separatorBuilder: (context, index) {
                      return const SizedBox(height: Dimensions.paddingSizeSmall);
                    },
                    itemBuilder: (context, index) {
                      return VariationDetailCard(
                        variant: serviceDetailsController.variantList[index],
                      );
                    },
                    itemCount: serviceDetailsController.variantList.length,
                  ),
                ]),
              ),
            ),
          );
        }
    );
  }
}
