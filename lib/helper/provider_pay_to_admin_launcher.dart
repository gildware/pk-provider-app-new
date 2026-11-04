import 'package:get/get.dart';
import 'package:panun_kaergar_provider/feature/payments/controller/payments_controller.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';

class ProviderPayToAdminLauncher {
  static const String _razorpayGateway = 'razor_pay';

  static DigitalPaymentMethod? defaultRazorpayGateway() {
    for (final method in PaymentConfigHelper.enabledDigitalPaymentGateways()) {
      if ((method.gateway ?? '').trim().toLowerCase() == _razorpayGateway) {
        return method;
      }
    }
    return null;
  }

  static Future<void> start({
    required double amount,
    String fromPage = 'dashboard',
  }) async {
    final config = Get.find<SplashController>().configModel.content;

    if (config?.digitalPayment == 0) {
      showCustomSnackBar('no_payment_option_available'.tr);
      return;
    }

    final gateway = defaultRazorpayGateway();
    if (gateway == null || (gateway.gateway ?? '').isEmpty) {
      showCustomSnackBar('no_payment_method_available'.tr);
      return;
    }

    final minimumPayable = config?.minimumPayableAmount ?? 0;
    if (minimumPayable > amount) {
      showCustomSnackBar(
        '${'minimum_payable_amount'.tr} ${PriceConverter.convertPrice(minimumPayable)}',
      );
      return;
    }

    final providerId =
        Get.find<UserProfileController>().providerModel?.content?.providerInfo?.id;
    if (providerId == null || providerId.isEmpty) {
      showCustomSnackBar('transaction_failed'.tr, type: ToasterMessageType.error);
      return;
    }

    try {
      final accessToken = await PaymentAccessTokenHelper.forProvider();
      final platform = GetPlatform.isWeb ? 'web' : 'app';
      final callbackUrl = ApiUrlHelper.resolveBaseUrl();

      final paymentUrl = Uri.parse('${ApiUrlHelper.resolveBaseUrl()}/payment')
          .replace(
        queryParameters: {
          'payment_method': gateway.gateway!,
          'provider_id': providerId,
          'access_token': accessToken,
          'callback': callbackUrl,
          'payment_platform': platform,
          'is_pay_to_admin': '1',
          'native_sdk': '1',
          'amount': amount.toString(),
        },
      ).toString();

      await DigitalPaymentLauncher.start(
        paymentUrl: paymentUrl,
        fromPage: fromPage,
        gateway: gateway.gateway,
      );

      if (Get.isRegistered<PaymentsController>()) {
        await Get.find<PaymentsController>().refreshAll();
      }
      await Get.find<UserProfileController>().getProviderInfo(reload: true);
    } catch (_) {
      showCustomSnackBar('transaction_failed'.tr, type: ToasterMessageType.error);
    }
  }
}
