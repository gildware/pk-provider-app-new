import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:panun_kaergar_provider/feature/suggest_service/model/suggest_service_model.dart';
import 'package:panun_kaergar_provider/feature/suggest_service/widgets/admin_feedback.dart';
import 'package:get/get.dart';

class SuggestServiceItemView extends StatelessWidget {
  final SuggestedService suggestedService;
  final int index;

  const SuggestServiceItemView({super.key, required this.suggestedService, required this.index});

  Color _statusColor(BuildContext context) {
    if (suggestedService.status == 'pending') {
      return Theme.of(context).primaryColor;
    }
    if (suggestedService.status == 'denied') {
      return Theme.of(context).colorScheme.error;
    }
    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(context);
    return Padding(padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor , borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
          border: Border.all(color: Theme.of(context).hintColor.withValues(alpha:0.05)),
        ),
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start,children: [
          Row(children: [
            if(suggestedService.category != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
              child: CustomImage(
                height: 20, width: 20, fit: BoxFit.cover,
                image: suggestedService.category?.resolvedImageUrl ?? "",
              ),
            ),

            Expanded(child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
                child: Text(
                  suggestedService.category?.name??"",
                  style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge),
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                ),
            )),

            InkWell(
              onTap: () => Get.bottomSheet(AdminFeedbackBottomSheet(index: index)),
              child: Container(
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(Dimensions.paddingSizeExtraSmall),
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: Dimensions.paddingSizeExtraSmall,
                  horizontal: Dimensions.paddingSizeSmall,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      Images.approvedStatusIcon,
                      width: 16,
                      color: statusColor,
                    ),
                    const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                    Text(
                      suggestedService.status?.tr ?? '',
                      style: robotoMedium.copyWith(
                        color: statusColor,
                        fontSize: Dimensions.fontSizeSmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ]),
          const SizedBox(height: Dimensions.paddingSizeExtraSmall),

          RichText(text: TextSpan(children: <TextSpan>[
            TextSpan(text: "suggested_service".tr,
              style: robotoRegular.copyWith(
                  color: Theme.of(Get.context!).
                  textTheme.bodyLarge!.color!.withValues(alpha:0.6),
                  fontSize: Dimensions.fontSizeDefault,
                  fontWeight: FontWeight.w400
              ),
            ),
            TextSpan(text: ' ',
              style: robotoRegular.copyWith(
                  color: Theme.of(Get.context!).
                  textTheme.bodyLarge!.color!.withValues(alpha:0.6),
                  fontSize: Dimensions.fontSizeDefault,
                  fontWeight: FontWeight.w400
              ),
            ),
            TextSpan(text: suggestedService.serviceName ?? "", style: robotoRegular.copyWith(
                color: Theme.of(Get.context!).
                textTheme.bodyLarge!.color,
                fontSize: Dimensions.fontSizeDefault,
                fontWeight: FontWeight.w400
            )),
          ])),
          const SizedBox(height: Dimensions.paddingSizeSmall),

          Container(
            width: Get.width,
            decoration: BoxDecoration(
                color: Theme.of(context).hintColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(Dimensions.paddingSizeExtraSmall)
            ),
            padding: EdgeInsets.all(Dimensions.paddingSizeSmall),
            child: RichText(text: TextSpan(children: <TextSpan>[
              TextSpan(text: "description".tr,
                style: robotoRegular.copyWith(
                    color: Theme.of(Get.context!).
                    textTheme.bodyLarge!.color!.withValues(alpha:0.6),
                    fontSize: Dimensions.fontSizeDefault,
                    fontWeight: FontWeight.w400
                ),
              ),
              TextSpan(text: ' ',
                style: robotoRegular.copyWith(
                    color: Theme.of(Get.context!).
                    textTheme.bodyLarge!.color!.withValues(alpha:0.6),
                    fontSize: Dimensions.fontSizeDefault,
                    fontWeight: FontWeight.w400
                ),
              ),
              TextSpan(text: suggestedService.serviceDescription ?? "", style: robotoRegular.copyWith(
                  color: Theme.of(Get.context!).
                  textTheme.bodyLarge!.color,
                  fontSize: Dimensions.fontSizeDefault,
                  fontWeight: FontWeight.w400
              )),
            ])),
          ),
        ]),
      ),
    );
  }
}

