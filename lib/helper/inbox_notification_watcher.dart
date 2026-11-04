import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:panun_kaergar_provider/feature/auth/controller/auth_controller.dart';
import 'package:panun_kaergar_provider/feature/notifications/controller/notification_controller.dart';
import 'package:panun_kaergar_provider/feature/notifications/model/notofication_model.dart';
import 'package:panun_kaergar_provider/feature/open_request/controller/open_request_controller.dart';
import 'package:panun_kaergar_provider/helper/notification_helper.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';

class InboxNotificationWatcher extends GetxService with WidgetsBindingObserver {
  Timer? _timer;
  bool _baselineEstablished = false;
  final Set<String> _knownIds = <String>{};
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
    _timer = Timer.periodic(pollInterval, (_) => unawaited(_pollInbox()));
    unawaited(_pollInbox());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    if (_observerAttached) {
      WidgetsBinding.instance.removeObserver(this);
      _observerAttached = false;
    }
    _isRunning = false;
  }

  void markSeen(String id) {
    if (id.isEmpty) {
      return;
    }
    _knownIds.add(id);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _isForeground = state == AppLifecycleState.resumed;
    if (_isForeground) {
      unawaited(_pollInbox());
    }
  }

  bool _canPoll() {
    if (!_isForeground) {
      return false;
    }
    if (!Get.isRegistered<AuthController>() || !Get.find<AuthController>().isLoggedIn()) {
      return false;
    }
    return Get.isRegistered<NotificationController>();
  }

  Future<void> _pollInbox() async {
    if (_isPolling || !_canPoll()) {
      return;
    }

    _isPolling = true;
    try {
      final repo = Get.find<NotificationController>().notificationRepo;
      final response = await repo.getNotification(1);
      if (response.statusCode != 200) {
        return;
      }

      final rows = response.body['content']?['data'] as List<dynamic>? ?? [];
      final newlyAlerted = <Data>[];

      for (final raw in rows) {
        if (raw is! Map) {
          continue;
        }
        final item = Data.fromJson(Map<String, dynamic>.from(raw));
        final id = item.id?.trim() ?? '';
        if (id.isEmpty) {
          continue;
        }

        if (_knownIds.contains(id)) {
          continue;
        }
        _knownIds.add(id);

        if (_baselineEstablished && item.notificationType?.trim().toLowerCase() == 'open_request') {
          final pending = Get.isRegistered<UserProfileController>() &&
              Get.find<UserProfileController>().isPendingAdminVerification;
          if (!pending) {
            newlyAlerted.add(item);
          }
        }
      }

      _baselineEstablished = true;

      for (final item in newlyAlerted) {
        await _presentOpenRequestBanner(item);
      }

      if (newlyAlerted.isNotEmpty) {
        if (Get.isRegistered<NotificationController>()) {
          unawaited(Get.find<NotificationController>().getUnreadNotificationCount());
        }
        if (Get.isRegistered<OpenRequestController>()) {
          unawaited(Get.find<OpenRequestController>().getList(1));
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('InboxNotificationWatcher poll failed: $e');
      }
    } finally {
      _isPolling = false;
    }
  }

  Future<void> _presentOpenRequestBanner(Data item) async {
    final title = item.title?.trim() ?? '';
    if (title.isEmpty) {
      return;
    }

    final data = <String, String>{
      'type': 'open_request',
      'title': title,
      'body': item.description?.trim() ?? '',
      'push_notification_id': item.id ?? '',
      'image': item.coverImageFullPath ?? '',
    };

    try {
      await NotificationHelper.showNotification(
        RemoteMessage(data: data),
        false,
        FlutterLocalNotificationsPlugin(),
        forceLocalBanner: true,
      );
    } catch (e) {
      if (kDebugMode) {
        print('InboxNotificationWatcher banner failed: $e');
      }
    }
  }
}
