import 'package:panun_kaergar_provider/feature/service_details/model/service_details_model.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';

enum ServiceTabControllerState { serviceOverview, priceTable, faq, review }

class ServiceDetailsTabController extends GetxController with GetTickerProviderStateMixin {
  TabController? controller;
  var servicePageCurrentState = ServiceTabControllerState.serviceOverview;

  void resetForNewService() {
    servicePageCurrentState = ServiceTabControllerState.serviceOverview;
    controller?.index = 0;
    update();
  }

  void initTabController({required int length}) {
    if (length <= 0) {
      return;
    }

    if (controller == null) {
      controller = TabController(vsync: this, length: length);
      update();
      return;
    }

    if (controller!.length == length) {
      return;
    }

    final previousIndex = controller!.index.clamp(0, length - 1);
    final oldController = controller!;
    controller = TabController(
      vsync: this,
      length: length,
      initialIndex: previousIndex,
    );
    update();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (oldController != controller) {
        oldController.dispose();
      }
    });
  }

  void updateServicePageCurrentState(ServiceTabControllerState state) {
    servicePageCurrentState = state;
    update();
  }

  int tabLength({required bool hasFaqs}) => hasFaqs ? 4 : 3;

  int reviewTabIndex({required bool hasFaqs}) => hasFaqs ? 3 : 2;

  int faqTabIndex() => 2;

  List<Widget> serviceDetailsTabs(ServiceModel? service, {required bool hasFaqs}) {
    final reviewCount = service?.ratingCount ?? 0;
    final reviewLabel = reviewCount > 0 ? 'Reviews ($reviewCount)' : 'Reviews';

    final tabs = <Widget>[
      _serviceDetailsTab(Icons.article_outlined, 'Overview'),
      _serviceDetailsTab(Icons.payments_outlined, 'price_table'.tr),
    ];

    if (hasFaqs) {
      tabs.add(_serviceDetailsTab(Icons.help_outline_rounded, 'FAQs'));
    }

    tabs.add(_serviceDetailsTab(Icons.star_outline_rounded, reviewLabel));
    return tabs;
  }

  Widget _serviceDetailsTab(IconData icon, String label) {
    return Tab(
      height: 40,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
