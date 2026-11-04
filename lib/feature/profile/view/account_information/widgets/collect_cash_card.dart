
import 'package:panun_kaergar_provider/feature/payments/controller/payments_controller.dart';
import 'package:panun_kaergar_provider/feature/payments/helper/provider_net_balance_helper.dart';
import 'package:panun_kaergar_provider/feature/payments/widget/net_balance_card_widget.dart';
import 'package:get/get.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';

class CollectCashCard extends StatelessWidget {
  const CollectCashCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSizeDefault,
        vertical: Dimensions.paddingSizeDefault,
      ),
      child: GetBuilder<PaymentsController>(builder: (paymentsController) {
        if (paymentsController.overviewLoading && paymentsController.overview == null) {
          return Shimmer(
            duration: const Duration(seconds: 2),
            interval: const Duration(seconds: 1),
            color: Theme.of(context).hintColor.withValues(alpha: 0.2),
            colorOpacity: 0.3,
            enabled: true,
            child: Container(
              height: 160,
              width: MediaQuery.of(context).size.width,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: Theme.of(context).cardColor,
              ),
            ),
          );
        }

        final net = ProviderNetBalanceHelper.net;
        if (net == null || !ProviderNetBalanceHelper.hasOutstandingBalance) {
          return const SizedBox();
        }

        return NetBalanceCardWidget(net: net);
      }),
    );
  }
}
