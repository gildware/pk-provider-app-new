import 'package:panun_kaergar_provider/feature/payments/controller/payments_controller.dart';
import 'package:panun_kaergar_provider/feature/payments/model/provider_payments_model.dart';
import 'package:get/get.dart';

/// Net balance from the payments overview API — the provider's actual settlement balance.
class ProviderNetBalanceHelper {
  static ProviderPaymentsNetBalance? get net {
    if (!Get.isRegistered<PaymentsController>()) return null;
    return Get.find<PaymentsController>().overview?.netBalance;
  }

  static double get displayAmount => net?.amount ?? 0;

  static bool get providerOwesCompany => net?.direction == 'provider_pays_company';

  static bool get companyOwesProvider => net?.direction == 'company_pays_provider';

  static bool get hasOutstandingBalance {
    final amount = displayAmount;
    return amount > 0.009 &&
        (providerOwesCompany || companyOwesProvider);
  }

  static double get payableDisplayAmount =>
      providerOwesCompany ? displayAmount : 0;

  static double get receivableDisplayAmount =>
      companyOwesProvider ? displayAmount : 0;
}
