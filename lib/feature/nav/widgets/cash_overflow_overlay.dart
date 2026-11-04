import 'package:panun_kaergar_provider/feature/nav/widgets/cash_overflow_dialog.dart';
import 'package:panun_kaergar_provider/feature/payments/helper/provider_net_balance_helper.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:get/get.dart';

/// Net-balance cash-limit overflow banner.
class CashOverflowOverlay extends StatelessWidget {
  const CashOverflowOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<UserProfileController>(builder: (userProfileController) {
      final cashLimitStatus =
          userProfileController.providerModel?.content?.providerInfo?.cashLimitStatus ?? 'available';
      final payablePercent = userProfileController.getNetBalanceCashLimitPercent();
      final netDueAmount = ProviderNetBalanceHelper.payableDisplayAmount;

      final config = Get.find<SplashController>().configModel.content;
      final overFlowDialogStatus = userProfileController.showOverflowDialog &&
          userProfileController.providerModel != null &&
          config?.suspendOnCashInHandLimit == 1 &&
          config?.digitalPayment == 1;

      final shouldShow = (cashLimitStatus == '80_percent' ||
              cashLimitStatus == '100_percent' ||
              payablePercent >= 80) &&
          netDueAmount > 0 &&
          overFlowDialogStatus &&
          !userProfileController.trialWidgetNotShow;

      if (!shouldShow) {
        return const SizedBox.shrink();
      }

      return SafeArea(
        child: Align(
          alignment: Alignment.bottomRight,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 90),
            child: CashOverflowDialog(
              payablePercent: payablePercent >= 100 ? payablePercent : (payablePercent >= 80 ? payablePercent : 80),
              amount: netDueAmount,
            ),
          ),
        ),
      );
    });
  }
}
