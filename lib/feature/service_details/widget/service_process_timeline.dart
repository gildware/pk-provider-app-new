import 'package:panun_kaergar_provider/feature/booking/widget/timeline/connectors.dart';
import 'package:panun_kaergar_provider/feature/booking/widget/timeline/indicator_theme.dart';
import 'package:panun_kaergar_provider/feature/booking/widget/timeline/indicators.dart';
import 'package:panun_kaergar_provider/feature/booking/widget/timeline/timeline_theme.dart';
import 'package:panun_kaergar_provider/feature/booking/widget/timeline/timeline_tile_builder.dart';
import 'package:panun_kaergar_provider/feature/booking/widget/timeline/timelines.dart';
import 'package:panun_kaergar_provider/feature/service_details/model/service_overview_content_model.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:get/get.dart';

class ServiceProcessTimeline extends StatelessWidget {
  final List<ServiceOverviewItem> items;
  final Color primary;
  final Color bodyColor;
  final Color mutedColor;

  const ServiceProcessTimeline({
    super.key,
    required this.items,
    required this.primary,
    required this.bodyColor,
    required this.mutedColor,
  });

  static const List<String> _stepColorKeys = ['green', 'blue', 'purple', 'orange'];

  Color _stepAccentColor(ServiceOverviewItem item, int index) {
    final colorKey = item.color?.trim();
    if (colorKey?.isNotEmpty ?? false) {
      return serviceOverviewAccentColor(colorKey, primary);
    }

    final iconColorKey = _iconAccentColorKey(item.icon);
    if (iconColorKey != null) {
      return serviceOverviewAccentColor(iconColorKey, primary);
    }

    return serviceOverviewAccentColor(
      _stepColorKeys[index % _stepColorKeys.length],
      primary,
    );
  }

  String? _iconAccentColorKey(String? icon) {
    switch (icon) {
      case 'calendar':
      case 'location':
      case 'tools':
      case 'support':
        return 'blue';
      case 'verified':
      case 'check':
      case 'warranty':
      case 'quality':
        return 'green';
      case 'sparkle':
      case 'door':
      case 'building':
      case 'wood':
        return 'purple';
      case 'pricing':
      case 'home':
      case 'shop':
        return 'orange';
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Timeline.tileBuilder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      theme: TimelineThemeData(
        nodePosition: 0,
        indicatorTheme: const IndicatorThemeData(position: 0, size: 32),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: Get.find<LocalizationController>().isLtr ? 0 : 8,
      ),
      builder: TimelineTileBuilder.connected(
        connectionDirection: ConnectionDirection.before,
        itemCount: items.length,
        contentsBuilder: (_, index) => _ServiceProcessStepTile(
          item: items[index],
          bodyColor: bodyColor,
          mutedColor: mutedColor,
          primary: primary,
          isLast: index == items.length - 1,
        ),
        connectorBuilder: (_, index, ___) {
          final accent = _stepAccentColor(items[index], index);
          return SolidLineConnector(
            color: accent.withValues(alpha: 0.35),
            thickness: 2,
          );
        },
        indicatorBuilder: (_, index) {
          final item = items[index];
          final accent = _stepAccentColor(item, index);
          final hasIcon = item.icon?.trim().isNotEmpty ?? false;
          return DotIndicator(
            color: accent,
            child: Center(
              child: hasIcon
                  ? Icon(
                      serviceOverviewIconData(item.icon),
                      size: 16,
                      color: Colors.white,
                    )
                  : Text(
                      '${index + 1}',
                      style: robotoBold.copyWith(
                        fontSize: 12,
                        color: Colors.white,
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }
}

class _ServiceProcessStepTile extends StatelessWidget {
  final ServiceOverviewItem item;
  final Color primary;
  final Color bodyColor;
  final Color mutedColor;
  final bool isLast;

  const _ServiceProcessStepTile({
    required this.item,
    required this.primary,
    required this.bodyColor,
    required this.mutedColor,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final title = item.title ?? item.text ?? '';
    final description = item.description?.trim();

    return Padding(
      padding: EdgeInsets.only(
        left: Dimensions.paddingSizeDefault,
        right: Dimensions.paddingSizeSmall,
        bottom: isLast ? 0 : Dimensions.paddingSizeDefault,
        top: 2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (item.image?.isNotEmpty ?? false) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                height: 120,
                width: double.infinity,
                child: CustomImage(
                  image: item.image!,
                  placeholder: Images.servicePlaceholder,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: Dimensions.paddingSizeSmall),
          ],
          Text(
            title,
            style: robotoMedium.copyWith(
              fontSize: Dimensions.fontSizeDefault,
              color: bodyColor,
            ),
          ),
          if (description?.isNotEmpty ?? false) ...[
            const SizedBox(height: Dimensions.paddingSizeExtraSmall),
            Text(
              description!,
              style: robotoRegular.copyWith(
                fontSize: Dimensions.fontSizeSmall,
                color: mutedColor,
                height: 1.45,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
