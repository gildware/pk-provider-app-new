import 'package:get/get.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';

class OpenRequestInterestDialog extends StatefulWidget {
  final OpenRequestModel item;
  final bool requireNote;
  final String titleKey;
  final String hintLabelKey;
  final String hintFieldKey;
  final String submitKey;
  final Color? submitColor;
  final void Function(String note) onSubmit;

  const OpenRequestInterestDialog({
    super.key,
    required this.item,
    required this.onSubmit,
    this.requireNote = false,
    this.titleKey = 'im_interested',
    this.hintLabelKey = 'interest_message_optional',
    this.hintFieldKey = 'write_a_message',
    this.submitKey = 'im_interested',
    this.submitColor,
  });

  @override
  State<OpenRequestInterestDialog> createState() => _OpenRequestInterestDialogState();
}

class _OpenRequestInterestDialogState extends State<OpenRequestInterestDialog> {
  final TextEditingController _messageController = TextEditingController();
  final FocusNode _messageFocus = FocusNode();
  String? _error;

  @override
  void dispose() {
    _messageController.dispose();
    _messageFocus.dispose();
    super.dispose();
  }

  void _submit() {
    final note = _messageController.text.trim();
    if (widget.requireNote && note.length < 3) {
      setState(() {
        _error = 'reject_reason_required'.tr;
      });
      return;
    }
    Get.back();
    widget.onSubmit(note);
  }

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      borderSide: BorderSide(color: Theme.of(context).hintColor.withValues(alpha: 0.35)),
    );
    final errorColor = Theme.of(context).colorScheme.error;

    return Dialog(
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      backgroundColor: Theme.of(context).cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Dimensions.radiusDefault)),
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.titleKey.tr,
                style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
              ),
              const SizedBox(height: 6),
              Text(
                widget.item.title,
                style: robotoMedium.copyWith(
                  fontSize: Dimensions.fontSizeDefault,
                  color: Theme.of(context).textTheme.bodyLarge?.color?.withValues(alpha: 0.8),
                ),
              ),
              const SizedBox(height: Dimensions.paddingSizeDefault),
              Text(
                widget.hintLabelKey.tr,
                style: robotoRegular.copyWith(
                  fontSize: Dimensions.fontSizeSmall,
                  color: Theme.of(context).hintColor,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _messageController,
                focusNode: _messageFocus,
                autofocus: true,
                minLines: 3,
                maxLines: 5,
                maxLength: 500,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                textCapitalization: TextCapitalization.sentences,
                style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault),
                onChanged: (_) {
                  if (_error != null) {
                    setState(() => _error = null);
                  }
                },
                decoration: InputDecoration(
                  hintText: widget.hintFieldKey.tr,
                  hintStyle: robotoRegular.copyWith(
                    fontSize: Dimensions.fontSizeDefault,
                    color: Theme.of(context).hintColor,
                  ),
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surface,
                  contentPadding: const EdgeInsets.all(12),
                  border: border,
                  enabledBorder: border,
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                    borderSide: BorderSide(color: widget.submitColor ?? Theme.of(context).primaryColor),
                  ),
                  errorText: _error,
                  errorStyle: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: errorColor),
                  counterStyle: robotoRegular.copyWith(
                    fontSize: Dimensions.fontSizeExtraSmall,
                    color: Theme.of(context).hintColor,
                  ),
                ),
              ),
              const SizedBox(height: Dimensions.paddingSizeDefault),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Get.back(),
                      style: TextButton.styleFrom(
                        backgroundColor: Theme.of(context).hintColor.withValues(alpha: 0.25),
                        minimumSize: const Size(0, 44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                        ),
                      ),
                      child: Text(
                        'cancel'.tr,
                        style: robotoBold.copyWith(
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: Dimensions.paddingSizeDefault),
                  Expanded(
                    child: CustomButton(
                      btnTxt: widget.submitKey.tr,
                      height: 44,
                      radius: Dimensions.radiusSmall,
                      color: widget.submitColor,
                      onPressed: _submit,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
