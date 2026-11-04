import 'package:panun_kaergar_provider/feature/service_details/model/service_details_model.dart';
import 'package:panun_kaergar_provider/feature/service_details/model/service_overview_content_model.dart';
import 'package:panun_kaergar_provider/helper/navigation_helper.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';

class ServiceDetailsHeroHeader extends StatelessWidget {
  final ServiceModel service;
  final bool showOverlayActions;
  final double contentBottomInset;

  static const double mobileHeroHeight = 328;
  static const double _heroContentEdgeGap = Dimensions.paddingSizeEight;

  const ServiceDetailsHeroHeader({
    super.key,
    required this.service,
    this.showOverlayActions = true,
    this.contentBottomInset = 16,
  });

  double _heroHeight(BuildContext context) {
    if (ResponsiveHelper.isDesktop(context)) {
      return 320;
    }
    return mobileHeroHeight;
  }

  double _overlayContentTopInset(BuildContext context) {
    const overlayButtonSize = 40.0;
    const overlayTopPadding = Dimensions.paddingSizeTini;
    return MediaQuery.paddingOf(context).top +
        overlayTopPadding +
        overlayButtonSize;
  }

  List<Widget> _buildHeroContent({
    required BuildContext context,
    required List<_HeroInfoChipData> infoChips,
  }) {
    return [
      Text(
        service.name ?? '',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: robotoBold.copyWith(
          color: Colors.white,
          fontSize: Dimensions.fontSizeOverLarge,
          height: 1.15,
        ),
      ),
      if (service.shortDescription?.trim().isNotEmpty ?? false) ...[
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),
        Text(
          service.shortDescription!.trim(),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: robotoRegular.copyWith(
            color: Colors.white.withValues(alpha: 0.9),
            fontSize: Dimensions.fontSizeSmall,
            height: 1.35,
          ),
        ),
      ],
      if (infoChips.isNotEmpty) ...[
        const SizedBox(height: Dimensions.paddingSizeSmall),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < infoChips.length; i++) ...[
                if (i > 0) const SizedBox(width: Dimensions.paddingSizeSmall),
                _HeroInfoChip(data: infoChips[i]),
              ],
            ],
          ),
        ),
      ],
    ];
  }

  Widget _buildMobileOverlayActions(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          Dimensions.paddingSizeSmall,
          Dimensions.paddingSizeTini,
          Dimensions.paddingSizeSmall,
          0,
        ),
        child: Row(
          children: [
            _HeroCircleButton(
              icon: Icons.arrow_back_ios_new_rounded,
              onTap: () => popRouteOrGoHome(context: context),
            ),
          ],
        ),
      ),
    );
  }

  String _coverImage() {
    if (service.coverImageFullPath?.isNotEmpty ?? false) {
      return service.coverImageFullPath!;
    }
    return service.thumbnailFullPath ?? '';
  }

  List<_HeroInfoChipData> _infoChips() {
    final chips = <_HeroInfoChipData>[];

    final rating = service.avgRating ?? 0;
    if (rating > 0) {
      final count = service.ratingCount ?? 0;
      final countLabel = count >= 100 ? '$count+' : '$count';
      chips.add(_HeroInfoChipData(
        icon: Icons.star_rounded,
        iconColor: const Color(0xFFF97316),
        label: '${rating.toStringAsFixed(1)} ($countLabel)',
      ));
    }

    final topIcons = service.overviewContent?.topIcons ?? const [];
    for (final item in topIcons) {
      if (chips.length >= 4) {
        break;
      }
      final text = item.text?.trim();
      if (text == null || text.isEmpty) {
        continue;
      }
      chips.add(_HeroInfoChipData(
        icon: serviceOverviewIconData(item.icon),
        iconColor: serviceOverviewAccentColor(
          item.color,
          const Color(0xFF3B82F6),
        ),
        label: text,
      ));
    }

    if (chips.length < 2) {
      const fallbacks = [
        _HeroInfoChipData(
          icon: Icons.home_rounded,
          iconColor: Color(0xFF3B82F6),
          label: 'At Home',
        ),
        _HeroInfoChipData(
          icon: Icons.verified_user_rounded,
          iconColor: Color(0xFF22C55E),
          label: 'Warranty',
        ),
      ];
      for (final fallback in fallbacks) {
        if (chips.length >= 4) {
          break;
        }
        if (!chips.any((chip) => chip.label == fallback.label)) {
          chips.add(fallback);
        }
      }
    }

    return chips.take(4).toList();
  }

  @override
  Widget build(BuildContext context) {
    final heroHeight = _heroHeight(context);
    final infoChips = _infoChips();
    final hasMobileOverlay = showOverlayActions && ResponsiveHelper.isMobile(context);

    return SizedBox(
      width: Dimensions.webMaxWidth,
      height: heroHeight,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final heroContent = _buildHeroContent(
            context: context,
            infoChips: infoChips,
          );

          return Stack(
            fit: StackFit.expand,
            children: [
              CustomImage(
                image: _coverImage(),
                placeholder: Images.servicePlaceholder,
                fit: BoxFit.cover,
              ),
              ColoredBox(color: Colors.black.withValues(alpha: 0.45)),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomLeft,
                    end: Alignment.topRight,
                    colors: [
                      Colors.black.withValues(alpha: 0.88),
                      Colors.black.withValues(alpha: 0.62),
                      Colors.black.withValues(alpha: 0.28),
                      Colors.black.withValues(alpha: 0.18),
                    ],
                    stops: const [0.0, 0.42, 0.72, 1.0],
                  ),
                ),
              ),
              if (hasMobileOverlay)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: _buildMobileOverlayActions(context),
                ),
              Positioned(
                left: Dimensions.paddingSizeDefault,
                top: hasMobileOverlay
                    ? _overlayContentTopInset(context) + _heroContentEdgeGap
                    : _heroContentEdgeGap,
                bottom: contentBottomInset + _heroContentEdgeGap,
                right: constraints.maxWidth * 0.3,
                child: LayoutBuilder(
                  builder: (context, contentConstraints) {
                    return Align(
                      alignment: Alignment.centerLeft,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: contentConstraints.maxWidth,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: heroContent,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HeroCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color? iconColor;

  const _HeroCircleButton({
    required this.icon,
    required this.onTap,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.45),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, color: iconColor ?? Colors.white, size: 20),
        ),
      ),
    );
  }
}

class _HeroInfoChipData {
  final IconData icon;
  final Color iconColor;
  final String label;

  const _HeroInfoChipData({
    required this.icon,
    required this.iconColor,
    required this.label,
  });
}

class _HeroInfoChip extends StatelessWidget {
  final _HeroInfoChipData data;

  const _HeroInfoChip({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSizeSmall,
        vertical: Dimensions.paddingSizeExtraSmall,
      ),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(data.icon, color: data.iconColor, size: 14),
          const SizedBox(width: 6),
          Text(
            data.label,
            style: robotoMedium.copyWith(
              color: Colors.white,
              fontSize: Dimensions.fontSizeSmall,
            ),
          ),
        ],
      ),
    );
  }
}
