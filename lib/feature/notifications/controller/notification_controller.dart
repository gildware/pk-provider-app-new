import 'package:get/get.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:panun_kaergar_provider/feature/notifications/model/notofication_model.dart';


class NotificationController extends GetxController implements GetxService{
  final NotificationRepo notificationRepo;
  NotificationController({required this.notificationRepo});

  NotificationModel? _notificationModel;
  NotificationModel? get notificationModel => _notificationModel;
  List<String> dateList = [];
  List allNotificationList=[];
  List<dynamic> notificationList=[];


  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _paginationLoading = false;
  bool get paginationLoading => _paginationLoading;

  int _unreadNotificationCount = 0;
  int get unseenNotificationCount => _unreadNotificationCount;

  String _notificationFilter = 'all';
  String get notificationFilter => _notificationFilter;

  final Set<String> _locallyReadIds = {};
  bool _markAllReadPending = false;
  bool _isMarkingAllRead = false;
  bool get isMarkingAllRead => _isMarkingAllRead;

  int _totalNumberOfNotification=0;
  int get totalNumberOfNotification => _totalNumberOfNotification;

  List<String> get displayDateList {
    if (_notificationFilter == 'all') {
      return dateList;
    }
    final result = <String>[];
    for (int i = 0; i < dateList.length && i < notificationList.length; i++) {
      if (_groupHasUnread(notificationList[i])) {
        result.add(dateList[i]);
      }
    }
    return result;
  }

  List<dynamic> get displayNotificationList {
    if (_notificationFilter == 'all') {
      return notificationList;
    }
    final result = <dynamic>[];
    for (int i = 0; i < notificationList.length; i++) {
      final unread = _unreadItemsInGroup(notificationList[i]);
      if (unread.isNotEmpty) {
        result.add(unread);
      }
    }
    return result;
  }

  void setNotificationFilter(String filter) {
    if (_notificationFilter == filter) {
      return;
    }
    _notificationFilter = filter;
    update();
  }

  bool _groupHasUnread(dynamic group) {
    return _unreadItemsInGroup(group).isNotEmpty;
  }

  List<dynamic> _unreadItemsInGroup(dynamic group) {
    if (group is! List) {
      return [];
    }
    return group.where((item) => item is Data && item.isRead != true).toList();
  }

  int? _pageSize = 1;
  int _offset = 1;

  int get offset => _offset;
  int? get pageSize => _pageSize;

  ScrollController scrollController = ScrollController();

  @override
  void onInit(){
    super.onInit();
    scrollController.addListener(() {
      if(scrollController.position.maxScrollExtent/2 < scrollController.position.pixels) {
        if(_offset < _pageSize! ) {
          getNotifications(offset+1, reload: false);
        }
      }
    });
    if (Get.find<AuthController>().isLoggedIn()) {
      getUnreadNotificationCount();
    }
  }

  Future<void> getUnreadNotificationCount() async {
    final response = await notificationRepo.getUnreadCount();
    if (response.statusCode == 200) {
      final count = response.body['content']?['unread_count'];
      final serverCount = count is int ? count : int.tryParse('$count') ?? 0;
      if (_markAllReadPending) {
        if (serverCount == 0) {
          _markAllReadPending = false;
        }
        _unreadNotificationCount = 0;
      } else if (_locallyReadIds.isEmpty) {
        _unreadNotificationCount = serverCount;
      } else {
        _unreadNotificationCount = serverCount < _unreadNotificationCount
            ? serverCount
            : _unreadNotificationCount;
      }
      update();
    }
  }

  Future<void> refreshInboxFromPush() async {
    await getNotifications(1, reload: true, silent: true);
  }

  Future<void> getNotifications(int offset, {bool reload = true, bool silent = false})async{
    _offset = offset;

    Response response = await notificationRepo.getNotification(offset);

    if(reload){
      dateList =[];
      notificationList =[];
    }
    else {
      _paginationLoading = true;
      if (!silent) {
        update();
      }
    }
    if(response.statusCode == 200){

      allNotificationList =[];
      _totalNumberOfNotification = 0;
     _notificationModel =  NotificationModel.fromJson(response.body);

     _pageSize = response.body['content']['last_page'];

     _totalNumberOfNotification  = notificationModel!.content!.total??0;

      for (var data in notificationModel!.content!.data!) {
        _applyLocalReadState(data);
        if(!dateList.contains(DateConverter.dateStringMonthYear(DateTime.tryParse(data.createdAt!)))) {
          dateList.add(DateConverter.dateStringMonthYear(DateTime.tryParse(data.createdAt!)));
        }
      }

      for (var data in notificationModel!.content!.data!) {
        allNotificationList.add(data);
      }

      for(int i=0;i< dateList.length;i++){
       notificationList.add([]);
       for (var element in allNotificationList) {
         if(dateList[i]== DateConverter.dateStringMonthYear(DateTime.tryParse(element.createdAt!))){
           notificationList[i].add(element);
         }
       }
     }

      await getUnreadNotificationCount();
    } else{
      ApiChecker.checkApi(response);
    }
    _paginationLoading = false;
    _isLoading =false;
    update();
  }

  void _applyLocalReadState(Data data) {
    final id = data.id;
    if (id == null || id.isEmpty) {
      return;
    }
    if (data.isRead == true) {
      _locallyReadIds.remove(id);
      return;
    }
    if (_markAllReadPending || _locallyReadIds.contains(id)) {
      data.isRead = true;
    }
  }

  void _markLocalNotificationRead(String notificationId) {
    var didMark = false;
    _locallyReadIds.add(notificationId);
    for (final group in notificationList) {
      if (group is! List) continue;
      for (final item in group) {
        if (item is Data && item.id == notificationId && item.isRead != true) {
          item.isRead = true;
          didMark = true;
        }
      }
    }
    for (final item in allNotificationList) {
      if (item is Data && item.id == notificationId && item.isRead != true) {
        item.isRead = true;
        didMark = true;
      }
    }
    if (didMark && _unreadNotificationCount > 0) {
      _unreadNotificationCount--;
    }
    update();
  }

  void _markAllLocalNotificationsRead() {
    _markAllReadPending = true;
    _locallyReadIds.clear();
    for (final group in notificationList) {
      if (group is! List) continue;
      for (final item in group) {
        if (item is Data) {
          item.isRead = true;
        }
      }
    }
    for (final item in allNotificationList) {
      if (item is Data) {
        item.isRead = true;
      }
    }
    _unreadNotificationCount = 0;
    update();
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    if (notificationId.isEmpty) {
      return;
    }
    _markLocalNotificationRead(notificationId);
    final response = await notificationRepo.markAsRead(notificationId);
    if (response.statusCode == 200) {
      unawaited(getUnreadNotificationCount());
    }
  }

  Future<void> markAllNotificationsAsRead() async {
    if (_unreadNotificationCount <= 0 || _isMarkingAllRead) {
      return;
    }
    _isMarkingAllRead = true;
    update();
    _markAllLocalNotificationsRead();
    final response = await notificationRepo.markAllAsRead();
    _isMarkingAllRead = false;
    if (response.statusCode == 200) {
      showCustomSnackBar(
        'all_notifications_marked_as_read'.tr,
        type: ToasterMessageType.success,
      );
      unawaited(getUnreadNotificationCount());
    }
    update();
  }

  Future<void> handleInboxNotificationTap(Data notification) async {
    if (notification.id != null && notification.isRead != true) {
      unawaited(markNotificationAsRead(notification.id!));
    }

    final action = _resolveInboxAction(notification);

    Get.dialog(
      ImageDialog(
        imageUrl: notification.coverImageFullPath ?? '',
        title: notification.title?.trim() ?? '',
        subTitle: notification.description ?? '',
        actionButtonText: action?.labelKey.tr,
        onActionPressed: action?.onPressed,
      ),
    );
  }

  _InboxNotificationAction? _resolveInboxAction(Data notification) {
    final type = notification.notificationType?.trim().toLowerCase() ?? '';

    switch (type) {
      case 'booking':
      case 'booking_ignored':
      case 'offline-payment':
        final bookingIdentifier = _resolveBookingIdentifier(notification);
        if (bookingIdentifier != null && bookingIdentifier.isNotEmpty) {
          return _InboxNotificationAction(
            labelKey: 'view_booking',
            onPressed: () => _openBookingFromInbox(notification, bookingIdentifier),
          );
        }
        break;
      case 'review':
        return _InboxNotificationAction(
          labelKey: 'view_review',
          onPressed: () => NotificationHelper.openReviewNotificationTarget(),
        );
      case 'advertisement':
        return _InboxNotificationAction(
          labelKey: 'view_ads',
          onPressed: () => Get.toNamed(RouteHelper.getAdvertisementListScreen(count: 0)),
        );
      case 'withdraw':
        return _InboxNotificationAction(
          labelKey: 'see_transaction_history',
          onPressed: () => Get.toNamed(RouteHelper.getTransactionListRoute(fromPage: 'fromNotification')),
        );
      case 'open_request':
        return _InboxNotificationAction(
          labelKey: 'view_jobs',
          onPressed: NotificationHelper.openOpenJobsTab,
        );
    }

    return null;
  }

  String? _resolveBookingIdentifier(Data notification) {
    if (!_isBookingRelatedNotification(notification)) {
      return null;
    }

    return _bookingIdFromNotification(notification);
  }

  String? _bookingIdFromNotification(Data notification) {
    final bookingId = notification.bookingId?.trim();
    if (bookingId != null && bookingId.isNotEmpty) {
      return bookingId;
    }

    return _extractReadableIdFromText(notification.description)
        ?? _extractReadableIdFromText(notification.title);
  }

  bool _isBookingRelatedNotification(Data notification) {
    final type = notification.notificationType?.trim().toLowerCase() ?? '';
    return type == 'booking' || type == 'booking_ignored' || type == 'offline-payment';
  }

  String? _extractReadableIdFromText(String? text) {
    if (text == null || text.trim().isEmpty) {
      return null;
    }

    final match = RegExp(r'\(\s*([A-Z0-9]+)\s*\)').firstMatch(text);
    return match?.group(1)?.trim();
  }

  void _openBookingFromInbox(Data notification, String bookingIdentifier) {
    if (bookingIdentifier.isEmpty) {
      return;
    }

    final bookingType = notification.bookingType?.trim();
    final repeatType = notification.repeatType?.trim();
    if (bookingType == 'repeat' && repeatType == 'single') {
      Get.toNamed(
        RouteHelper.getBookingDetailsRoute(
          subBookingId: bookingIdentifier,
          fromPage: 'fromNotification',
        ),
      );
      return;
    }
    if (bookingType == 'repeat' && repeatType != 'single') {
      Get.toNamed(
        RouteHelper.getRepeatBookingDetailsRoute(
          bookingId: bookingIdentifier,
          fromPage: 'fromNotification',
        ),
      );
      return;
    }
    Get.toNamed(
      RouteHelper.getBookingDetailsRoute(
        bookingId: bookingIdentifier,
        fromPage: 'fromNotification',
      ),
    );
  }
}

class _InboxNotificationAction {
  const _InboxNotificationAction({required this.labelKey, required this.onPressed});

  final String labelKey;
  final VoidCallback onPressed;
}
