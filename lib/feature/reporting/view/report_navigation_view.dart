import 'package:panun_kaergar_provider/feature/reporting/view/booking_report.dart';
import 'package:panun_kaergar_provider/helper/get_di.dart' as di;
import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:get/get.dart';

class ReportNavigationView extends StatefulWidget {
  const ReportNavigationView({super.key});

  @override
  State<ReportNavigationView> createState() => _ReportNavigationViewState();
}

class _ReportNavigationViewState extends State<ReportNavigationView> {
  bool _navigating = false;

  @override
  void initState() {
    super.initState();
    di.ensureReportDependencies();
    WidgetsBinding.instance.addPostFrameCallback((_) => closeCustomDialogIfOpen());
  }

  void _openReport(Widget Function() pageBuilder) {
    if (_navigating) return;
    _navigating = true;
    di.ensureReportDependencies();
    Get.to(pageBuilder, preventDuplicates: true)?.whenComplete(() {
      if (mounted) {
        _navigating = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: "reports".tr),
      body: Padding(
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ReportItem(
                icon: Images.reportOverview2,
                title: 'earning_report',
                onTap: () => _openReport(() => const BusinessReport()),
              ),
            ),
            const SizedBox(width: Dimensions.paddingSizeDefault),
            Expanded(
              child: ReportItem(
                icon: Images.reportOverview3,
                title: 'booking_report',
                onTap: () => _openReport(() => const BookingReport()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ReportItem extends StatelessWidget {
  final Function() onTap;
  final String title;
  final String icon;
  const ReportItem({
    super.key,
    required this.onTap,
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Get.isDarkMode
          ? Theme.of(context).hintColor.withValues(alpha: 0.5)
          : Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
            border: Border.all(
              color: context.adaptivePrimaryColor.withValues(alpha: 0.2),
              width: 1,
            ),
            boxShadow: context.customThemeColors.lightShadow,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSizeSmall,
            vertical: Dimensions.paddingSizeLarge,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(icon, width: 80, height: 80),
              const SizedBox(height: Dimensions.paddingSizeDefault),
              Text(
                title.tr,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: robotoBold.copyWith(
                  fontSize: Dimensions.fontSizeDefault,
                  color: context.adaptivePrimaryColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
