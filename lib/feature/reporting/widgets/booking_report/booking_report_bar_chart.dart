import 'package:panun_kaergar_provider/helper/booking_status_variant_colors.dart';
import 'package:panun_kaergar_provider/helper/extension_helper.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:get/get.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class BookingReportBarChart extends StatelessWidget {
  const BookingReportBarChart({super.key});

  static const List<String> _stackOrder = [
    'pending',
    'accepted',
    'pending_cancellation',
    'ongoing',
    'on_hold',
    'completed',
    'canceled',
    'refunded',
  ];

  List<Map<String, dynamic>> _chartPoints(BookingReportController controller) {
    if (controller.barChartData.isEmpty) {
      return const [
        {'timeline': '0'},
        {'timeline': '1'},
        {'timeline': '2'},
      ];
    }
    return controller.barChartData;
  }

  List<String> _statusKeys(BookingReportController controller) {
    if (controller.barChartStatusKeys.isNotEmpty) {
      return controller.barChartStatusKeys;
    }
    final keys = <String>[];
    for (final status in _stackOrder) {
      final hasData = controller.barChartData.any(
        (point) => (point[status] as num? ?? 0) > 0,
      );
      if (hasData) {
        keys.add(status);
      }
    }
    return keys;
  }

  Color _statusColor(BuildContext context, String status) {
    return context.customThemeColors.buttonTextColorMap[status] ??
        BookingStatusVariantColors.solidTagBackground(
          BookingStatusVariantColors.variantForRawStatus(status),
        );
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<BookingReportController>(
      builder: (controller) {
        final points = _chartPoints(controller);
        final statusKeys = _statusKeys(controller);

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          color: Theme.of(context).cardColor,
          child: Column(
            children: [
              const SizedBox(height: Dimensions.paddingSizeSmall),
              Row(
                children: [
                  Image.asset(Images.dashboardEarning, height: 15, width: 15),
                  const SizedBox(width: Dimensions.paddingSizeSmall),
                  Text(
                    'booking_statistics'.tr,
                    style: robotoMedium.copyWith(
                      fontSize: Dimensions.fontSizeDefault,
                      color: Theme.of(context)
                          .textTheme
                          .bodyLarge
                          ?.color
                          ?.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Dimensions.paddingSizeSmall),
              SizedBox(
                height: 220,
                child: SfCartesianChart(
                  primaryXAxis: const CategoryAxis(
                    labelRotation: -45,
                    labelIntersectAction: AxisLabelIntersectAction.multipleRows,
                  ),
                  primaryYAxis: NumericAxis(
                    minimum: 0,
                    interval: 1,
                    decimalPlaces: 0,
                    title: AxisTitle(text: 'bookings'.tr),
                  ),
                  legend: Legend(
                    isVisible: statusKeys.isNotEmpty,
                    position: LegendPosition.bottom,
                    overflowMode: LegendItemOverflowMode.wrap,
                    textStyle: robotoRegular.copyWith(
                      fontSize: Dimensions.fontSizeExtraSmall,
                    ),
                  ),
                  tooltipBehavior: TooltipBehavior(
                    enable: true,
                    shared: true,
                  ),
                  series: statusKeys.isEmpty
                      ? <CartesianSeries<Map<String, dynamic>, String>>[
                          ColumnSeries<Map<String, dynamic>, String>(
                            dataSource: points,
                            xValueMapper: (point, _) =>
                                point['timeline']?.toString() ?? '',
                            yValueMapper: (_, __) => 0,
                            color: context.adaptivePrimaryColor
                                .withValues(alpha: 0.2),
                          ),
                        ]
                      : statusKeys
                          .map(
                            (status) => StackedColumnSeries<
                                Map<String, dynamic>, String>(
                              name: status.tr,
                              dataSource: points,
                              xValueMapper: (point, _) =>
                                  point['timeline']?.toString() ?? '',
                              yValueMapper: (point, _) {
                                final value = point[status];
                                if (value is num) {
                                  return value.toDouble();
                                }
                                return double.tryParse(
                                      value?.toString() ?? '',
                                    ) ??
                                    0;
                              },
                              color: _statusColor(context, status),
                              borderRadius: status == statusKeys.last
                                  ? const BorderRadius.vertical(
                                      top: Radius.circular(3),
                                    )
                                  : BorderRadius.zero,
                            ),
                          )
                          .toList(),
                ),
              ),
              const SizedBox(height: Dimensions.paddingSizeSmall),
            ],
          ),
        );
      },
    );
  }
}
