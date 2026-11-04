import 'package:get/get.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:panun_kaergar_provider/helper/mobile_app_icon_helper.dart';


class MenuButton extends StatelessWidget {
  final MenuModel? menu;
  final bool? isLogout;
  const MenuButton({super.key, this.menu,this.isLogout});

  static int crossAxisCount(BuildContext context) {
    if (ResponsiveHelper.isDesktop(context)) return 8;
    if (ResponsiveHelper.isTab(context)) return 7;
    return 4;
  }

  static double _boxSize(BuildContext context) {
    final count = crossAxisCount(context);
    final width = context.width > Dimensions.webMaxWidth ? Dimensions.webMaxWidth : context.width;
    final size = (width / count) - Dimensions.paddingSizeDefault;
    return size * 0.9;
  }

  static double labelHeight(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1.0);
    return (Dimensions.fontSizeSmall * scale * 2.6 + 2).clamp(32.0, 50.0);
  }

  static double gridExtent(BuildContext context) {
    return _boxSize(context) + Dimensions.paddingSizeExtraSmall + labelHeight(context);
  }

  static TextStyle _labelStyle(BuildContext context) {
    return robotoMedium.copyWith(
      fontSize: Dimensions.fontSizeSmall,
      height: 1.15,
    );
  }

  @override
  Widget build(BuildContext context) {
    final boxSize = _boxSize(context);
    final tileHeight = gridExtent(context);
    final iconSize = (boxSize - Dimensions.paddingSizeEight).clamp(34.0, 52.0);

    return InkWell(
      onTap: () async {
        if(isLogout!) {
          Get.back();
          if(Get.find<AuthController>().isLoggedIn()) {
            showCustomDialog(child: ConfirmationDialog(
              icon: Images.logout,
              title: 'are_you_sure_to_logout'.tr,
              onNoPressed: () {
                Get.back();
              },
              onYesPressed: () async {
                await Get.find<AuthController>().clearSharedData();
                Get.find<UserProfileController>().clearUserProfileData();
                Get.offAllNamed(RouteHelper.getSignInRoute(RouteHelper.splash));
              }, description: '',),barrierDismissible: true, useSafeArea: true,
            );
          }
        }else if(menu!.route!.startsWith('http')) {
          if(await canLaunchUrl(Uri.parse(menu!.route!))) {
            launchUrl(Uri.parse(menu!.route!));
          }
        }
        else if (menu?.route == RouteHelper.allServices) {
          Get.back();
          Future.microtask(() => Get.toNamed(RouteHelper.getAllServicesRoute()));
        }
        else {
          if(menu?.route == RouteHelper.businessPlan || menu?.route == RouteHelper.profile || menu?.route == RouteHelper.transactions || menu?.route == RouteHelper.payments || menu!.route!.contains(RouteHelper.html) || menu?.route == RouteHelper.mySubscription){
            Get.offNamed(menu!.route!);
          } else{
            Get.find<BusinessSubscriptionController>().openTrialEndBottomSheet().then((isTrial){
             if(isTrial){
               if( (menu!.routeValidation !=null &&  Get.find<UserProfileController>().checkAvailableFeatureInSubscriptionPlan(featureType: menu!.routeValidation!)) || menu!.routeValidation == null){
                 Get.offNamed(menu!.route!);
               }
             }else{
               Get.back();
             }
            });
          }
        }
      },

      child: SizedBox(
        height: tileHeight,
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.all(Radius.circular(Dimensions.paddingSizeExtraSmall)),
                color: Get.isDarkMode ? Colors.grey.withValues(alpha: 0.2) : Theme.of(context).primaryColor.withValues(alpha: 0.05),
              ),
              height: boxSize,
              padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
              margin: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeExtraSmall),
              alignment: Alignment.center,
              child: MobileAppIconHelper.icon(
                key: menu!.iconKey ?? '',
                fallbackAsset: menu!.icon!,
                width: iconSize,
                height: iconSize,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: Dimensions.paddingSizeExtraSmall),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: Text(
                  menu!.title!,
                  style: _labelStyle(context),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

