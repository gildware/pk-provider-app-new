import 'package:panun_kaergar_provider/helper/data_sync_helper.dart';
import 'package:panun_kaergar_provider/helper/error_logger.dart';
import 'package:get/get.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';

class SplashController extends GetxController implements GetxService {
  final SplashRepo splashRepo;
  SplashController({required this.splashRepo});




  ConfigModel _configModel = ConfigModel();
  bool _firstTimeConnectionCheck = true;
  bool _hasConnection = true;

  ConfigModel get configModel => _configModel;
  DateTime get currentTime => DateTime.now();
  bool get firstTimeConnectionCheck => _firstTimeConnectionCheck;
  bool get hasConnection => _hasConnection;

  bool _showCustomBookingButton = false;
  bool get showCustomBookingButton => _showCustomBookingButton;

  bool _showRedDotIconForCustomBooking = false;
  bool get showRedDotIconForCustomBooking => _showRedDotIconForCustomBooking;

  Future<bool> getConfigData({bool backgroundClientRefresh = false}) async {
    _hasConnection = true;
    var isSuccess = false;

    await DataSyncHelper.fetchAndSyncData(
      fetchFromLocal: () => splashRepo.getConfigData(source: DataSourceEnum.local),
      fetchFromClient: () => splashRepo.getConfigData(source: DataSourceEnum.client),
      backgroundClientRefresh: backgroundClientRefresh,
      onResponse: (body, source) {
        try {
          _configModel = ConfigModel.fromJson(body);
          isSuccess = _handleConfigSideEffects();
          update();
          if (Get.isRegistered<InAppCallController>()) {
            Get.find<InAppCallController>().update();
          }
          if (source == DataSourceEnum.client) {
            MobileAppIconHelper.invalidateCache();
            final context = Get.context;
            if (context != null && context.mounted) {
              unawaited(MobileAppIconHelper.ensureReady(context));
            }
          }
        } catch (e, stack) {
          ErrorLogger.record(e, stack, reason: 'SplashController config onResponse');
        }
      },
      suppressErrorWhenLocalSucceeded: true,
    );

    if (!isSuccess) {
      _hasConnection = false;
      update();
    }

    return isSuccess;
  }

  bool _handleConfigSideEffects() {
    var isSuccess = true;
    if (_configModel.content?.maintenanceMode?.maintenanceStatus == 1 &&
        _configModel.content?.maintenanceMode?.selectedMaintenanceSystem?.providerApp == 1 &&
        !AppConstants.avoidMaintenanceMode) {
      if (!Get.currentRoute.contains(RouteHelper.maintenanceRoute)) {
        Get.offAllNamed(RouteHelper.getMaintenanceRoute());
        Get.find<AuthController>().unsubscribeToken();
      }
    } else if ((Get.currentRoute.contains(RouteHelper.maintenanceRoute) &&
        (_configModel.content?.maintenanceMode?.maintenanceStatus == 0 ||
            _configModel.content?.maintenanceMode?.selectedMaintenanceSystem?.providerApp == 0))) {
      if (Get.find<AuthController>().isLoggedIn()) {
        Get.offAllNamed(RouteHelper.getInitialRoute());
      } else {
        Get.offAllNamed(RouteHelper.getSignInRoute('LogIn'));
      }
    } else if (_configModel.content?.maintenanceMode?.maintenanceStatus == 0) {
      if (_configModel.content?.maintenanceMode?.selectedMaintenanceSystem?.providerApp == 1) {
        if (_configModel.content?.maintenanceMode?.maintenanceTypeAndDuration?.maintenanceDuration ==
            'customize') {
          final startDate = ConfigHelper.maintenanceStartDate;
          if (startDate != null && startDate.isNotEmpty) {
            final now = DateTime.now();
            final specifiedDateTime = DateTime.parse(startDate);
            final difference = specifiedDateTime.difference(now);

            if (difference.inMinutes > 0 &&
                (difference.inMinutes < 60 || difference.inMinutes == 60)) {
              _startTimer(specifiedDateTime);
            }
          }
        }
      }
    }
    return isSuccess;
  }

  void _startTimer(DateTime startTime) {
    Timer.periodic(const Duration(seconds: 30), (Timer timer) {
      final now = DateTime.now();
      if (now.isAfter(startTime) || now.isAtSameMomentAs(startTime)) {
        timer.cancel();
        Get.offAllNamed(RouteHelper.getMaintenanceRoute());
        Get.find<AuthController>().unsubscribeToken();
      }
    });
  }

  void updateCustomBookingRedDotButtonStatus({required bool status, bool shouldUpdate = true}) {
    _showRedDotIconForCustomBooking = status;

    Future.delayed(const Duration(milliseconds: 200), (){
      if(shouldUpdate){
        update();
      }
    });
  }

  void updateCustomBookingButtonStatus({bool shouldUpdate = true, bool fromCustomBookingScreen = false}){

    _showCustomBookingButton = true;
    if(shouldUpdate){
      update();
    }

    
    Future.delayed(const Duration(seconds: 10), (){
      _showCustomBookingButton = false;
      if(shouldUpdate){
        update();
      }
    });


  }

  Future<bool> initSharedData() {
    return splashRepo.initSharedData();
  }

  bool showInitialLanguageScreen() {
    return splashRepo.showInitialLanguageScreen();
  }

  void disableShowInitialLanguageScreen() {
    splashRepo.disableShowInitialLanguageScreen();
  }

  Future<void> disableShowOnboardingScreen() async {
    await splashRepo.disableShowOnboardingScreen();
  }

  bool isShowOnboardingScreen() {
    return splashRepo.isShowOnboardingScreen();
  }

  void setFirstTimeConnectionCheck(bool isChecked) {
    _firstTimeConnectionCheck = isChecked;
  }

  Future<void> updateLanguage(bool isInitial) async {
    if (!Get.find<AuthController>().isLoggedIn()) {
      return;
    }

    Response response = await splashRepo.updateLanguage();

    if(!isInitial){
     if(response.statusCode == 200 && response.body['response_code'] == "default_200"){

     }else{
       showCustomSnackBar("${response.body['message']}");
     }
   }

  }
}
