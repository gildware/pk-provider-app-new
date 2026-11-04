import 'package:panun_kaergar_provider/feature/reporting/widgets/transation_report/booking_report_view.dart';
import 'package:panun_kaergar_provider/helper/get_di.dart' as di;
import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:get/get.dart';

class BookingReport extends StatelessWidget {
  const BookingReport({super.key});

  @override
  Widget build(BuildContext context) {
    di.ensureReportDependencies();
    return GetBuilder<BookingReportController>(
      builder: (bookingReportController) {
        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBar: ReportAppBarView(
            title: 'booking_report'.tr,
            fromPage: 'booking',
            isFiltered: bookingReportController.isFiltered,
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              bookingReportController.isFiltered
                  ? const Padding(
                      padding: EdgeInsets.all(Dimensions.paddingSizeDefault),
                      child: BookingReportFilteredWidget(),
                    )
                  : const SizedBox.shrink(),
              const Expanded(child: BookingReportView()),
            ],
          ),
        );
      },
    );
  }
}
