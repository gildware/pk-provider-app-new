import 'dart:async';

import 'package:panun_kaergar_provider/feature/auth/controller/auth_controller.dart';
import 'package:panun_kaergar_provider/feature/booking_requests/controller/booking_request_controller.dart';
import 'package:panun_kaergar_provider/feature/booking_requests/repo/service_request_repo.dart';
import 'package:panun_kaergar_provider/feature/dashboard/controller/dashboard_controller.dart';
import 'package:panun_kaergar_provider/feature/profile/controller/user_controller.dart';
import 'package:panun_kaergar_provider/helper/booking_notification_action_handler.dart';
import 'package:panun_kaergar_provider/common/enums/enums.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

class BookingAlertWatcher extends GetxService with WidgetsBindingObserver {
  Timer? _timer;
  bool _baselineEstablished = false;
  final Set<String> _knownPendingBookingIds = <String>{};
  final Set<String> _handledBookingIds = <String>{};
  bool _isForeground = true;
  bool _isRunning = false;
  bool _isPolling = false;
  bool _observerAttached = false;

  static const Duration pollInterval = Duration(seconds: 10);

  void start() {
    if (!GetPlatform.isMobile || _isRunning) {
      return;
    }
    _isRunning = true;
    if (!_observerAttached) {
      WidgetsBinding.instance.addObserver(this);
      _observerAttached = true;
    }
    _timer?.cancel();
    _timer = Timer.periodic(pollInterval, (_) => unawaited(_pollPendingBookings()));
    unawaited(_pollPendingBookings());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    if (_observerAttached) {
      WidgetsBinding.instance.removeObserver(this);
      _observerAttached = false;
    }
    _isRunning = false;
    // Keep known/handled IDs so remounting bottom-nav does not re-alert
    // every pending booking and storm the booking list API.
  }

  void resetBaseline() {
    _baselineEstablished = false;
    _knownPendingBookingIds.clear();
  }

  static void markBookingHandled(String bookingId) {
    if (Get.isRegistered<BookingAlertWatcher>()) {
      final watcher = Get.find<BookingAlertWatcher>();
      watcher._knownPendingBookingIds.add(bookingId);
      watcher._handledBookingIds.add(bookingId);
    }
  }

  static bool isBookingHandled(String bookingId) {
    if (Get.isRegistered<BookingAlertWatcher>()) {
      return Get.find<BookingAlertWatcher>()._handledBookingIds.contains(bookingId);
    }
    return false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _isForeground = state == AppLifecycleState.resumed;
    if (_isForeground) {
      unawaited(_pollPendingBookings());
    }
  }

  bool _canPoll() {
    if (!_isForeground) {
      return false;
    }
    if (!Get.isRegistered<AuthController>() ||
        !Get.find<AuthController>().isLoggedIn()) {
      return false;
    }
    if (!Get.isRegistered<UserProfileController>()) {
      return false;
    }
    final profile = Get.find<UserProfileController>();
    if (profile.isPendingAdminVerification) {
      return false;
    }
    if (profile.providerModel?.content?.providerInfo?.serviceAvailability != 1) {
      return false;
    }
    return true;
  }

  Future<void> _pollPendingBookings() async {
    if (_isPolling || !_canPoll()) {
      return;
    }
    if (!Get.isRegistered<BookingRequestRepo>()) {
      return;
    }

    _isPolling = true;
    try {
      final response = await Get.find<BookingRequestRepo>().getBookingRequestData(
        'pending',
        1,
        ServiceType.all,
        includeTabCounts: false,
      );
      if (response.statusCode != 200) {
        return;
      }

      final bookings =
          response.body['content']?['bookings']?['data'] as List<dynamic>? ??
          [];

      final newlyAlerted = <Map<String, dynamic>>[];

      for (final raw in bookings) {
        if (raw is! Map) {
          continue;
        }
        final booking = Map<String, dynamic>.from(raw);
        final bookingId = booking['id']?.toString();
        if (bookingId == null || bookingId.isEmpty) {
          continue;
        }

        if (_knownPendingBookingIds.contains(bookingId) ||
            _handledBookingIds.contains(bookingId)) {
          continue;
        }

        _knownPendingBookingIds.add(bookingId);

        if (_baselineEstablished) {
          newlyAlerted.add(booking);
        }
      }

      _baselineEstablished = true;

      // One dashboard/list refresh per poll, not per booking.
      for (final booking in newlyAlerted) {
        await _presentNewBookingAlert(booking, refreshLists: false);
      }
      if (newlyAlerted.isNotEmpty) {
        _refreshBookingSurfaces();
      }
    } catch (e) {
      if (kDebugMode) {
        print('BookingAlertWatcher poll failed: $e');
      }
    } finally {
      _isPolling = false;
    }
  }

  void _refreshBookingSurfaces() {
    if (Get.isRegistered<DashboardController>()) {
      Get.find<DashboardController>().getDashboardData(reload: true);
    }
    if (Get.isRegistered<BookingRequestController>()) {
      Get.find<BookingRequestController>().getBookingRequestList(
        Get.find<BookingRequestController>().bookingStatus,
        1,
        reload: true,
      );
    }
  }

  Future<void> _presentNewBookingAlert(
    Map<String, dynamic> booking, {
    bool refreshLists = true,
  }) async {
    final bookingId = booking['id']?.toString() ?? '';
    if (bookingId.isEmpty) {
      return;
    }

    final readableId = booking['readable_id']?.toString();
    final subCategory = booking['sub_category']?['name']?.toString();
    final title = readableId != null && readableId.isNotEmpty
        ? 'Booking #$readableId'
        : 'New Booking Received';
    final body = subCategory ?? '';

    final data = <String, dynamic>{
      'type': 'booking',
      'booking_id': bookingId,
      'booking_status': 'pending',
      'title': title,
      'body': body,
      'booking_type': booking['is_repeat_booking'] == 1 ? 'repeat' : 'regular',
      'repeat_type': booking['booking_type']?.toString() ?? '',
    };

    WidgetsBinding.instance.addPostFrameCallback((_) {
      BookingNotificationActionHandler.showBookingAlert(data);
    });

    if (refreshLists) {
      _refreshBookingSurfaces();
    }
  }
}
