import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:get/get.dart';

class ProviderPayAmountBottomSheet extends StatefulWidget {
  final double maxAmount;
  final double minimumAmount;

  const ProviderPayAmountBottomSheet({
    super.key,
    required this.maxAmount,
    required this.minimumAmount,
  });

  static Future<void> show({
    required double maxAmount,
    required double minimumAmount,
  }) {
    return Get.bottomSheet(
      ProviderPayAmountBottomSheet(
        maxAmount: maxAmount,
        minimumAmount: minimumAmount,
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  State<ProviderPayAmountBottomSheet> createState() =>
      _ProviderPayAmountBottomSheetState();
}

class _ProviderPayAmountBottomSheetState
    extends State<ProviderPayAmountBottomSheet> {
  final TextEditingController _amountController = TextEditingController();
  final FocusNode _amountFocusNode = FocusNode();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _amountController.text = _formatAmountForInput(widget.maxAmount);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _amountFocusNode.dispose();
    super.dispose();
  }

  String _formatAmountForInput(double amount) {
    if ((amount - amount.roundToDouble()).abs() < 0.001) {
      return amount.round().toString();
    }
    return amount.toStringAsFixed(2);
  }

  Future<void> _submitPayment() async {
    if (_isSubmitting) return;

    final rawAmount = _amountController.text.trim();
    if (rawAmount.isEmpty) {
      showCustomSnackBar('enter_amount_first'.tr, type: ToasterMessageType.info);
      return;
    }

    final amount = double.tryParse(rawAmount);
    if (amount == null || amount <= 0) {
      showCustomSnackBar('enter_valid_amount'.tr, type: ToasterMessageType.info);
      return;
    }

    if (amount > widget.maxAmount + 0.009) {
      showCustomSnackBar('amount_exceeds_due_balance'.tr, type: ToasterMessageType.info);
      return;
    }

    if (widget.minimumAmount > 0 && amount < widget.minimumAmount - 0.009) {
      showCustomSnackBar(
        '${'minimum_payable_amount'.tr} ${PriceConverter.convertPrice(widget.minimumAmount)}',
        type: ToasterMessageType.info,
      );
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _isSubmitting = true);

    Get.back();
    await ProviderPayToAdminLauncher.start(amount: amount);

    if (mounted) {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSubmitting,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Padding(
          padding: EdgeInsets.only(
            left: Dimensions.paddingSizeLarge,
            right: Dimensions.paddingSizeLarge,
            top: Dimensions.paddingSizeLarge,
            bottom: MediaQuery.of(context).viewInsets.bottom +
                Dimensions.paddingSizeLarge,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  height: 5,
                  width: 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
                    color: Theme.of(context)
                        .disabledColor
                        .withValues(alpha: 0.5),
                  ),
                ),
              ),
              const SizedBox(height: Dimensions.paddingSizeLarge),
              Text(
                'pay_now'.tr,
                style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
              ),
              const SizedBox(height: Dimensions.paddingSizeSmall),
              Text(
                'provider_pay_amount_hint'.tr,
                style: robotoRegular.copyWith(
                  color: Theme.of(context).hintColor,
                  fontSize: Dimensions.fontSizeSmall,
                ),
              ),
              const SizedBox(height: Dimensions.paddingSizeSmall),
              Text(
                '${'payable_balance'.tr}: ${PriceConverter.convertPrice(widget.maxAmount)}',
                style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault),
              ),
              if (widget.minimumAmount > 0) ...[
                const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                Text(
                  '${'minimum_payable_amount'.tr}: ${PriceConverter.convertPrice(widget.minimumAmount)}',
                  style: robotoRegular.copyWith(
                    color: Theme.of(context).hintColor,
                    fontSize: Dimensions.fontSizeSmall,
                  ),
                ),
              ],
              const SizedBox(height: Dimensions.paddingSizeDefault),
              TextFieldTitle(title: 'amount'.tr, requiredMark: true),
              CustomTextFormField(
                inputType: const TextInputType.numberWithOptions(decimal: true),
                controller: _amountController,
                focusNode: _amountFocusNode,
                hintText: 'amount'.tr,
                maxLines: 1,
              ),
              const SizedBox(height: Dimensions.paddingSizeLarge),
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      btnTxt: 'pay_full_amount'.tr,
                      color: Theme.of(context).disabledColor.withValues(alpha: 0.2),
                      textColor: Theme.of(context).textTheme.bodyLarge?.color,
                      onPressed: _isSubmitting
                          ? null
                          : () {
                              _amountController.text =
                                  _formatAmountForInput(widget.maxAmount);
                            },
                    ),
                  ),
                  const SizedBox(width: Dimensions.paddingSizeSmall),
                  Expanded(
                    child: CustomButton(
                      btnTxt: 'pay_now'.tr,
                      isLoading: _isSubmitting,
                      onPressed: _isSubmitting ? null : _submitPayment,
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
