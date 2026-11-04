import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:get/get.dart';

class SubscribeUnsubscribeBottomSheet extends StatefulWidget {
  final bool isSubscribe;
  final ServiceSubCategoryModel? subCategoryModel;
  final SubscriptionModelData? subscriptionModelData;
  final int index;
  final String fromPage;

  const SubscribeUnsubscribeBottomSheet({
    super.key,
    required this.isSubscribe,
    this.subCategoryModel,
    required this.index,
    this.subscriptionModelData,
    required this.fromPage,
  });

  @override
  State<SubscribeUnsubscribeBottomSheet> createState() =>
      _SubscribeUnsubscribeBottomSheetState();
}

class _SubscribeUnsubscribeBottomSheetState
    extends State<SubscribeUnsubscribeBottomSheet> {
  bool _reviewDialogOpen = false;

  String get _subCategoryId =>
      widget.subCategoryModel?.id ??
      widget.subscriptionModelData?.subCategoryId ??
      '';

  Future<void> _openReviewDialog(ServiceCategoryController controller) async {
    if (_reviewDialogOpen || controller.isSubscriptionLoading) {
      return;
    }

    setState(() => _reviewDialogOpen = true);

    await Get.dialog<bool>(
      _ProfileReviewSubmissionDialog(
        onSubmit: () => controller.changeSubscriptionStatus(
          _subCategoryId,
          widget.index,
          fromPage: widget.fromPage,
          skipConfirmation: true,
        ),
      ),
      barrierDismissible: false,
    );

    if (mounted) {
      setState(() => _reviewDialogOpen = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ServiceCategoryController>(builder: (controller) {
      final buttonsDisabled =
          _reviewDialogOpen || controller.isSubscriptionLoading;

      return Padding(
        padding: const EdgeInsets.only(top: Dimensions.paddingSizeLarge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 5,
              width: 40,
              decoration: BoxDecoration(
                color: Theme.of(context).hintColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
              ),
            ),
            const SizedBox(height: Dimensions.paddingSizeLarge),
            Image(
              image: AssetImage(Images.settingsLoading),
              height: 100,
              width: 100,
            ),
            const SizedBox(height: Dimensions.paddingSizeLarge),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                widget.isSubscribe
                    ? 'ready_to_provide'.tr
                    : 'are_you_sure_to_unsubscribe'.tr,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: robotoBold.copyWith(fontSize: 16),
              ),
            ),
            const SizedBox(height: Dimensions.paddingSizeDefault),
            Padding(
              padding: const EdgeInsets.only(
                left: Dimensions.paddingSizeLarge * 1.5,
                right: Dimensions.paddingSizeLarge * 1.5,
              ),
              child: Text(
                !widget.isSubscribe
                    ? 'not_get_any_notification_for_unsubscription'.tr
                    : widget.subCategoryModel?.name ?? '',
                maxLines: 2,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: Dimensions.paddingSizeLarge),
            Padding(
              padding: const EdgeInsets.only(
                left: Dimensions.paddingSizeExtraLarge,
                right: Dimensions.paddingSizeExtraLarge,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: CustomButton(
                      btnTxt: 'no'.tr,
                      isShowLoadingButton: false,
                      color: Theme.of(context)
                          .primaryColorLight
                          .withValues(alpha: 0.1),
                      onPressed: buttonsDisabled ? null : () => Get.back(),
                      textColor: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.color
                          ?.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(width: Dimensions.paddingSizeDefault),
                  Expanded(
                    child: CustomButton(
                      isShowLoadingButton: false,
                      btnTxt: widget.isSubscribe
                          ? 'yes_subscribe'.tr
                          : 'unsubscribe'.tr,
                      onPressed: buttonsDisabled
                          ? null
                          : () => _openReviewDialog(controller),
                      transparent: false,
                      color: widget.isSubscribe
                          ? null
                          : Theme.of(context)
                              .colorScheme
                              .tertiary
                              .withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Dimensions.paddingSizeLarge * 2),
          ],
        ),
      );
    });
  }
}

class _ProfileReviewSubmissionDialog extends StatefulWidget {
  final Future<ResponseModel> Function() onSubmit;

  const _ProfileReviewSubmissionDialog({required this.onSubmit});

  @override
  State<_ProfileReviewSubmissionDialog> createState() =>
      _ProfileReviewSubmissionDialogState();
}

class _ProfileReviewSubmissionDialogState
    extends State<_ProfileReviewSubmissionDialog> {
  bool _isSubmitting = false;

  Future<void> _handleConfirm() async {
    if (_isSubmitting) {
      return;
    }

    setState(() => _isSubmitting = true);

    final response = await widget.onSubmit();

    if (!mounted) {
      return;
    }

    if (response.isSuccess != true) {
      setState(() => _isSubmitting = false);
      if (response.message != null && response.message!.isNotEmpty) {
        showCustomSnackBar(response.message);
      }
      return;
    }

    Get.back(result: true);

    if (Get.isBottomSheetOpen == true) {
      Get.back();
    }

    if (response.message != null && response.message!.isNotEmpty) {
      showCustomSnackBar(response.message, type: ToasterMessageType.success);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      elevation: 0,
      insetPadding: const EdgeInsets.all(20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      ),
      backgroundColor: Theme.of(context).cardColor,
      clipBehavior: Clip.antiAliasWithSaveLayer,
      child: SizedBox(
        width: 400,
        child: Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
                child: Image.asset(Images.warning, width: 50),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Dimensions.paddingSizeSmall,
                ),
                child: Text(
                  trLabel('profile_review_warning_title'),
                  textAlign: TextAlign.center,
                  style: robotoMedium.copyWith(
                    fontSize: Dimensions.fontSizeLarge,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                child: Text(
                  trLabel('profile_review_warning_message'),
                  style: robotoRegular.copyWith(
                    fontSize: Dimensions.fontSizeDefault,
                    color: Theme.of(context).hintColor,
                    height: 1.35,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: Dimensions.paddingSizeLarge),
              Row(
                children: [
                  const SizedBox(width: Dimensions.paddingSizeLarge),
                  Expanded(
                    child: TextButton(
                      onPressed: _isSubmitting ? null : () => Get.back(result: false),
                      style: TextButton.styleFrom(
                        backgroundColor: Theme.of(context)
                            .hintColor
                            .withValues(alpha: 0.3),
                        minimumSize: const Size(Dimensions.webMaxWidth, 40),
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(Dimensions.radiusSmall),
                        ),
                      ),
                      child: Text(
                        trLabel('no'),
                        textAlign: TextAlign.center,
                        style: robotoBold.copyWith(
                          color: Theme.of(context).textTheme.bodyLarge!.color,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: Dimensions.paddingSizeLarge),
                  Expanded(
                    child: CustomButton(
                      color: const Color(0xFFF24646),
                      btnTxt: trLabel('yes'),
                      isLoading: _isSubmitting,
                      onPressed: _isSubmitting ? null : _handleConfirm,
                      radius: Dimensions.radiusSmall,
                      height: 40,
                    ),
                  ),
                  const SizedBox(width: Dimensions.paddingSizeLarge),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
