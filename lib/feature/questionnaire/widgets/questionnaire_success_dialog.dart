import 'package:get/get.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';

class QuestionnaireSuccessDialog extends StatelessWidget {
  const QuestionnaireSuccessDialog({super.key});

  static Future<void> showAndGoHome() async {
    await Get.dialog(
      const QuestionnaireSuccessDialog(),
      barrierDismissible: false,
    );
  }

  void _goHome() {
    if (Get.isDialogOpen ?? false) {
      Get.back();
    }
    Get.offAllNamed(RouteHelper.getInitialRoute());
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;

    return Dialog(
      elevation: 0,
      insetPadding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault + 2),
      ),
      backgroundColor: Theme.of(context).cardColor,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          Dimensions.paddingSizeLarge,
          Dimensions.paddingSizeLarge,
          Dimensions.paddingSizeLarge,
          Dimensions.paddingSizeDefault,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: primary.withValues(alpha: 0.12),
              ),
              child: Icon(
                Icons.check_circle_rounded,
                size: 42,
                color: primary,
              ),
            ),
            const SizedBox(height: Dimensions.paddingSizeDefault),
            Text(
              trLabel('questionnaire_success_title'),
              textAlign: TextAlign.center,
              style: robotoBold.copyWith(
                fontSize: Dimensions.fontSizeLarge,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
            const SizedBox(height: Dimensions.paddingSizeSmall),
            Text(
              trLabel('questionnaire_success_subtitle'),
              textAlign: TextAlign.center,
              style: robotoRegular.copyWith(
                fontSize: Dimensions.fontSizeDefault,
                color: Theme.of(context).hintColor,
                height: 1.4,
              ),
            ),
            const SizedBox(height: Dimensions.paddingSizeLarge),
            CustomButton(
              btnTxt: trLabel('back_to_homepage'),
              onPressed: _goHome,
            ),
            const SizedBox(height: Dimensions.paddingSizeSmall),
          ],
        ),
      ),
    );
  }
}
