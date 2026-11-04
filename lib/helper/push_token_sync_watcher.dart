import 'dart:async';

import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:get/get.dart';

/// Re-syncs the FCM token when the app returns to the foreground so rotated
/// tokens reach the server without requiring a cold start.
class PushTokenSyncWatcher extends GetxService with WidgetsBindingObserver {
  bool _started = false;
  DateTime? _lastResumeSync;

  static const Duration resumeThrottle = Duration(minutes: 5);

  void start() {
    if (!GetPlatform.isMobile || _started) {
      return;
    }
    _started = true;
    WidgetsBinding.instance.addObserver(this);
  }

  void stop() {
    if (!_started) {
      return;
    }
    _started = false;
    WidgetsBinding.instance.removeObserver(this);
    _lastResumeSync = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      return;
    }

    final now = DateTime.now();
    if (_lastResumeSync != null &&
        now.difference(_lastResumeSync!) < resumeThrottle) {
      return;
    }
    _lastResumeSync = now;

    if (!Get.isRegistered<AuthRepo>() || !Get.find<AuthRepo>().isLoggedIn()) {
      return;
    }

    unawaited(Get.find<AuthController>().updateToken());
  }
}
