import 'package:get/get.dart';

class SubscriptionStatusHelper {
  static bool isPending({int? subscriptionPending}) => subscriptionPending == 1;

  static bool canChange({
    required int? subscriptionPending,
  }) {
    return !isPending(subscriptionPending: subscriptionPending);
  }

  static String cardButtonLabel({
    required int? isSubscribed,
    required int? subscriptionPending,
    required String? pendingSubscriptionAction,
  }) {
    if (isPending(subscriptionPending: subscriptionPending)) {
      return pendingSubscriptionAction == 'unsubscribe'
          ? 'unsubscription_pending_approval'.tr
          : 'subscription_pending_approval'.tr;
    }
    return isSubscribed == 1 ? 'already_subscribed'.tr : 'subscribe'.tr;
  }

  static String detailButtonLabel({
    required int? isSubscribed,
    required int? subscriptionPending,
    required String? pendingSubscriptionAction,
  }) {
    if (isPending(subscriptionPending: subscriptionPending)) {
      return pendingSubscriptionAction == 'unsubscribe'
          ? 'unsubscription_pending_approval'.tr
          : 'subscription_pending_approval'.tr;
    }
    return isSubscribed == 1
        ? 'unsubscribe_to_this_subcategory'.tr
        : 'subscribe_to_this_subcategory'.tr;
  }

  static void applyPendingState({
    required int? isSubscribed,
    required void Function(int subscriptionPending, String pendingSubscriptionAction) onApply,
  }) {
    final action = isSubscribed == 1 ? 'unsubscribe' : 'subscribe';
    onApply(1, action);
  }
}
