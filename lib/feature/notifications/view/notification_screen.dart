import 'dart:async';
import 'package:panun_kaergar_provider/feature/notifications/widget/notification_shimmer.dart';
import 'package:panun_kaergar_provider/feature/notifications/widget/notification_avatar.dart';
import 'package:panun_kaergar_provider/feature/notifications/model/notofication_model.dart';
import 'package:get/get.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';


class NotificationScreen extends StatefulWidget {
  final String? fromNotificationPage;
  const NotificationScreen({super.key,this.fromNotificationPage});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  Timer? _inboxPollTimer;

  @override
  void initState() {
    super.initState();
    Get.find<NotificationController>().getNotifications(1, reload: true);
    _inboxPollTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (Get.isRegistered<NotificationController>()) {
        Get.find<NotificationController>().refreshInboxFromPush();
      }
    });
  }

  @override
  void dispose() {
    _inboxPollTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPopScopeWidget(
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: CustomAppBar(
          title: "notifications".tr,
          usePrimaryColor: true,
          onBackPressed: widget.fromNotificationPage == "notification" ? (){
            Get.offAllNamed(RouteHelper.getInitialRoute());
          } : null,
        ),
        body: GetBuilder<NotificationController>(builder: (controller) {
          if (controller.notificationModel == null) {
            return const NotificationShimmer();
          }

          final displayDates = controller.displayDateList;
          final displayNotifications = controller.displayNotificationList;

          return Column(
            children: [
              _NotificationInboxHeader(
                selectedFilter: controller.notificationFilter,
                unreadCount: controller.unseenNotificationCount,
                isMarkingAllRead: controller.isMarkingAllRead,
                onFilterChanged: controller.setNotificationFilter,
                onMarkAllRead: controller.markAllNotificationsAsRead,
                primaryColor: context.adaptivePrimaryColor,
              ),
              Expanded(
                child: controller.dateList.isEmpty
                    ? Center(child: NoDataScreen(text: 'empty_notifications'.tr, type: NoDataType.notification))
                    : displayDates.isEmpty
                        ? Center(child: NoDataScreen(text: 'no_unread_notifications'.tr, type: NoDataType.notification))
                        : RefreshIndicator(
                            color: context.adaptivePrimaryColor,
                            backgroundColor: Theme.of(context).cardColor,
                            onRefresh: () async {
                              controller.getNotifications(1);
                            },
                            child: Column(
                              children: [
                                Expanded(
                                  child: ListView.builder(
                                    itemBuilder: (context, index0) {
                                      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: Dimensions.paddingSizeDefault,
                                            vertical: Dimensions.paddingSizeDefault,
                                          ),
                                          child: Text(
                                            displayDates[index0].toString(),
                                            style: robotoBold.copyWith(
                                              fontSize: Dimensions.fontSizeLarge,
                                              color: Theme.of(context).textTheme.bodyLarge!.color!.withValues(alpha: 0.7),
                                            ),
                                            textDirection: TextDirection.ltr,
                                          ),
                                        ),
                                        Container(
                                          decoration: BoxDecoration(
                                            boxShadow: Get.isDarkMode
                                                ? null
                                                : [
                                                    BoxShadow(
                                                      offset: const Offset(0, 1),
                                                      blurRadius: 3,
                                                      color: Colors.black.withValues(alpha: 0.08),
                                                    ),
                                                  ],
                                            color: Theme.of(context).cardColor,
                                          ),
                                          child: ListView.separated(
                                            itemBuilder: (context, index1) {
                                              final item = displayNotifications[index0][index1] as Data;
                                              return InkWell(
                                                onTap: () => controller.handleInboxNotificationTap(item),
                                                child: Container(
                                                  color: item.isRead == true
                                                      ? Theme.of(context).cardColor
                                                      : Theme.of(context).hintColor.withValues(alpha: 0.08),
                                                  padding: const EdgeInsets.symmetric(
                                                    horizontal: Dimensions.paddingSizeDefault,
                                                    vertical: Dimensions.paddingSizeSmall,
                                                  ),
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Row(
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          NotificationAvatar(
                                                            senderImageFullPath: item.senderImageFullPath,
                                                            senderType: item.senderType,
                                                            coverImageFullPath: item.coverImageFullPath,
                                                            size: 30,
                                                          ),
                                                          const SizedBox(width: Dimensions.paddingSizeDefault),
                                                          Expanded(
                                                            child: Column(
                                                              crossAxisAlignment: CrossAxisAlignment.start,
                                                              children: [
                                                                Text(
                                                                  item.title.toString().trim(),
                                                                  style: robotoMedium.copyWith(
                                                                    color: Theme.of(context).textTheme.bodyLarge!.color!.withValues(
                                                                          alpha: item.isRead == true ? 0.7 : 1,
                                                                        ),
                                                                    fontSize: Dimensions.fontSizeDefault,
                                                                    fontWeight: item.isRead == true ? FontWeight.w500 : FontWeight.w700,
                                                                  ),
                                                                ),
                                                                const SizedBox(height: Dimensions.paddingSizeSmall),
                                                                Text(
                                                                  '${item.description}',
                                                                  style: robotoRegular.copyWith(
                                                                    color: Theme.of(context).textTheme.bodyLarge!.color!.withValues(alpha: 0.5),
                                                                    fontSize: Dimensions.fontSizeDefault,
                                                                  ),
                                                                  maxLines: 2,
                                                                ),
                                                                const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                                                                Align(
                                                                  alignment: Alignment.centerRight,
                                                                  child: Text(
                                                                    DateConverter.convertStringTimeOnly(
                                                                      DateConverter.isoUtcStringToLocalDate(item.createdAt ?? ''),
                                                                    ),
                                                                    style: robotoRegular.copyWith(
                                                                      color: Theme.of(context).textTheme.bodyLarge!.color!.withValues(alpha: 0.5),
                                                                      fontSize: Dimensions.fontSizeSmall,
                                                                    ),
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                          if (item.isRead != true)
                                                            Container(
                                                              width: 8,
                                                              height: 8,
                                                              margin: const EdgeInsets.only(left: 8, top: 4),
                                                              decoration: BoxDecoration(
                                                                color: context.adaptivePrimaryColor,
                                                                shape: BoxShape.circle,
                                                              ),
                                                            ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              );
                                            },
                                            shrinkWrap: true,
                                            physics: const NeverScrollableScrollPhysics(),
                                            itemCount: displayNotifications[index0].length,
                                            separatorBuilder: (BuildContext context, int index) {
                                              return Divider(color: Theme.of(context).hintColor, thickness: 0.3);
                                            },
                                          ),
                                        ),
                                      ]);
                                    },
                                    shrinkWrap: true,
                                    physics: const AlwaysScrollableScrollPhysics(),
                                    itemCount: displayDates.length,
                                    padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeLarge),
                                    controller: controller.scrollController,
                                  ),
                                ),
                                controller.paginationLoading
                                    ? CircularProgressIndicator(color: Theme.of(context).hoverColor)
                                    : const SizedBox.shrink(),
                              ],
                            ),
                          ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _NotificationInboxHeader extends StatelessWidget {
  final String selectedFilter;
  final int unreadCount;
  final bool isMarkingAllRead;
  final ValueChanged<String> onFilterChanged;
  final VoidCallback onMarkAllRead;
  final Color primaryColor;

  const _NotificationInboxHeader({
    required this.selectedFilter,
    required this.unreadCount,
    required this.isMarkingAllRead,
    required this.onFilterChanged,
    required this.onMarkAllRead,
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    final canMarkAllRead = unreadCount > 0 && !isMarkingAllRead;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        Dimensions.paddingSizeDefault,
        Dimensions.paddingSizeSmall,
        Dimensions.paddingSizeDefault,
        Dimensions.paddingSizeSmall,
      ),
      color: Theme.of(context).cardColor,
      child: Row(
        children: [
          _FilterChip(
            label: 'all'.tr,
            isSelected: selectedFilter == 'all',
            primaryColor: primaryColor,
            onTap: () => onFilterChanged('all'),
          ),
          const SizedBox(width: Dimensions.paddingSizeSmall),
          _FilterChip(
            label: 'unread'.tr,
            isSelected: selectedFilter == 'unread',
            primaryColor: primaryColor,
            count: unreadCount,
            onTap: () => onFilterChanged('unread'),
          ),
          const Spacer(),
          TextButton(
            onPressed: canMarkAllRead ? onMarkAllRead : null,
            style: TextButton.styleFrom(
              foregroundColor: primaryColor,
              disabledForegroundColor: Theme.of(context).hintColor,
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'mark_all_as_read'.tr,
              style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color primaryColor;
  final int? count;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.primaryColor,
    required this.onTap,
    this.count,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor : Colors.grey.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: robotoMedium.copyWith(
                fontSize: Dimensions.fontSizeSmall,
                color: isSelected ? Colors.white : Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
            if (count != null && count! > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white.withValues(alpha: 0.2) : primaryColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: robotoMedium.copyWith(
                    fontSize: Dimensions.fontSizeExtraSmall,
                    color: isSelected ? Colors.white : primaryColor,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
