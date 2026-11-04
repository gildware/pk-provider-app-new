import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:get/get.dart';

enum ConnectivityBannerStatus { hidden, offline }

class ConnectivityWatcher extends GetxController with WidgetsBindingObserver {
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  Timer? _timer;
  bool _isRunning = false;
  bool _isForeground = true;
  DateTime? _startedAt;
  int _consecutiveOfflineChecks = 0;
  ConnectivityBannerStatus _status = ConnectivityBannerStatus.hidden;

  static const Duration pollInterval = Duration(seconds: 30);
  static const Duration startupGracePeriod = Duration(seconds: 8);
  static const int _offlineChecksRequired = 2;

  ConnectivityBannerStatus get status => _status;
  bool get showBanner => _status != ConnectivityBannerStatus.hidden;

  String get message {
    switch (_status) {
      case ConnectivityBannerStatus.offline:
        return 'no_internet_connection'.tr;
      case ConnectivityBannerStatus.hidden:
        return '';
    }
  }

  ToasterMessageType get messageType {
    switch (_status) {
      case ConnectivityBannerStatus.offline:
        return ToasterMessageType.error;
      case ConnectivityBannerStatus.hidden:
        return ToasterMessageType.info;
    }
  }

  void start() {
    if (!GetPlatform.isMobile || _isRunning) {
      return;
    }
    _isRunning = true;
    _startedAt = DateTime.now();
    WidgetsBinding.instance.addObserver(this);
    _subscription?.cancel();
    _subscription = Connectivity().onConnectivityChanged.listen((_) {
      unawaited(_evaluateConnectivity());
    });
    _timer?.cancel();
    _timer = Timer.periodic(pollInterval, (_) => unawaited(_evaluateConnectivity()));
    unawaited(_evaluateConnectivity());
  }

  void stop() {
    if (!_isRunning) {
      return;
    }
    _isRunning = false;
    _subscription?.cancel();
    _subscription = null;
    _timer?.cancel();
    _timer = null;
    WidgetsBinding.instance.removeObserver(this);
    _consecutiveOfflineChecks = 0;
    _setStatus(ConnectivityBannerStatus.hidden);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _isForeground = state == AppLifecycleState.resumed;
    if (_isForeground) {
      unawaited(_evaluateConnectivity());
    }
  }

  Future<void> _evaluateConnectivity() async {
    if (!_isRunning || !_isForeground) {
      return;
    }

    try {
      final results = await Connectivity().checkConnectivity();
      final isOffline = results.every((status) => status == ConnectivityResult.none);

      if (isOffline) {
        _consecutiveOfflineChecks++;
        if (!_isWithinStartupGrace() &&
            _consecutiveOfflineChecks >= _offlineChecksRequired) {
          _setStatus(ConnectivityBannerStatus.offline);
        }
        return;
      }

      _consecutiveOfflineChecks = 0;
      _setStatus(ConnectivityBannerStatus.hidden);
    } catch (e) {
      if (kDebugMode) {
        print('ConnectivityWatcher check failed: $e');
      }
    }
  }

  bool _isWithinStartupGrace() {
    final startedAt = _startedAt;
    if (startedAt == null) {
      return false;
    }
    return DateTime.now().difference(startedAt) < startupGracePeriod;
  }

  void _setStatus(ConnectivityBannerStatus nextStatus) {
    if (_status == nextStatus) {
      return;
    }
    _status = nextStatus;
    update();
  }

  @override
  void onClose() {
    stop();
    super.onClose();
  }
}
