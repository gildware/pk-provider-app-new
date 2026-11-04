import 'package:panun_kaergar_provider/common/widgets/custom_loader.dart';
import 'package:panun_kaergar_provider/helper/route_helper.dart';
import 'package:panun_kaergar_provider/feature/profile/controller/user_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

void showCustomDialog({required Widget child, bool barrierDismissible = false, useSafeArea = true}){

  Future.delayed(const Duration(milliseconds: 10), (){
    Get.find<UserProfileController>().trialWidgetShow(route: "show-dialog");
  });

  Get.dialog(child, barrierDismissible: barrierDismissible, useSafeArea: useSafeArea).then((value){
    Get.find<UserProfileController>().trialWidgetShow(route: Get.currentRoute.contains(RouteHelper.businessPlan) ? "show-dialog" :"");
  });
}

void closeCustomDialogIfOpen() {
  if (Get.isDialogOpen ?? false) {
    Get.back();
  }
}

Future<void> withLoaderDialog(Future<void> Function() action) async {
  showCustomDialog(child: const CustomLoader());
  try {
    await action();
  } finally {
    closeCustomDialogIfOpen();
  }
}