import 'package:demandium_provider/feature/reporting/view/booking_report.dart';
import 'package:demandium_provider/helper/get_di.dart' as di;
import 'package:demandium_provider/util/core_export.dart';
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
      body: Column(
        children: [
          ReportItem(
            icon: Images.reportOverview2,
            title: 'earning_report',
            onTap: () => _openReport(() => const BusinessReport()),
          ),
          ReportItem(
            icon: Images.reportOverview3,
            title: 'booking_report',
            onTap: () => _openReport(() => const BookingReport()),
          ),
        ],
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
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: Dimensions.paddingSizeSmall,
        horizontal: Dimensions.paddingSizeDefault,
      ),
      child: Material(
        color: Get.isDarkMode
            ? Theme.of(context).hintColor.withValues(alpha: 0.5)
            : Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Ink(
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              boxShadow: context.customThemeColors.lightShadow,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSizeDefault,
              vertical: Dimensions.paddingSizeExtraLarge,
            ),
            child: Column(
              children: [
                Image.asset(icon, width: 40),
                const SizedBox(height: Dimensions.paddingSizeSmall),
                Text(
                  title.tr,
                  style: robotoBold.copyWith(
                    fontSize: Dimensions.fontSizeLarge,
                    color: context.adaptivePrimaryColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
