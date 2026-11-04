import 'package:panun_kaergar_provider/feature/service_details/widget/variation_detail_card.dart';
import 'package:get/get.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';

class VariantBottomSheet extends StatefulWidget {
  const VariantBottomSheet({super.key});


  @override
  State<VariantBottomSheet> createState() => _ProductBottomSheetState();
}

class _ProductBottomSheetState extends State<VariantBottomSheet> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    if(ResponsiveHelper.isDesktop(context)) {
      return  Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Dimensions.radiusSmall)),
        insetPadding: const EdgeInsets.all(Dimensions.paddingSizeExtraLarge),
        clipBehavior: Clip.antiAliasWithSaveLayer,
        child: pointerInterceptor(),
      );
    }
    return pointerInterceptor();
  }
  GetBuilder<ServiceDetailsController> pointerInterceptor(){
    return GetBuilder<ServiceDetailsController>(builder: (serviceDetailsController){
      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: Dimensions.paddingSizeDefault,vertical: Dimensions.paddingSizeSmall
        ),
        margin: const EdgeInsets.only(top: Dimensions.paddingSizeDefault),

        decoration: BoxDecoration(

          color: Theme.of(context).cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(

          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                GestureDetector(
                  onTap: () => Get.back(),
                  child: const Icon(Icons.close, size: 25),
                ),
              ],
            ),

            const SizedBox(height: Dimensions.paddingSizeSmall,),

            ClipRRect( borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
              child: CustomImage(height: 80, width: 80, fit: BoxFit.cover,
                image: serviceDetailsController.serviceDetailsModel?.content?.thumbnailFullPath ??"",
              ),
            ),

            const SizedBox(height: Dimensions.paddingSizeDefault,),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
              child: Text(serviceDetailsController.serviceDetailsModel!.content!.name!,
                style: robotoMedium.copyWith(color: Theme.of(context).textTheme.bodyLarge!.color!.withValues(alpha:0.8)),
              ),
            ),

            const SizedBox(height: Dimensions.paddingSizeDefault,),

            Text("${serviceDetailsController.variantList.length}  ${'variation_available'.tr}",
              style: robotoRegular.copyWith(color: Theme.of(context).textTheme.bodyLarge!.color!.withValues(alpha:0.6)),
              maxLines: 2,

            ),

            const SizedBox(height: Dimensions.paddingSizeSmall,),
            Expanded(
              child: ListView.builder(

                itemBuilder: (context,index){
                  return Padding(
                    padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall, left: 2, right: 2),
                    child: VariationDetailCard(
                      variant: serviceDetailsController.variantList[index],
                    ),
                  );
                },
                itemCount: serviceDetailsController.variantList.length,
              ),
            ),
          ],
        ),
      );
    });
  }
}
