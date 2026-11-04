import 'package:panun_kaergar_provider/feature/service_details/model/service_overview_content_model.dart';
import 'package:panun_kaergar_provider/feature/service_details/widget/service_process_timeline.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:get/get.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:html/dom.dart' as dom;
import 'package:panun_kaergar_provider/feature/service_details/widget/service_description_html_styles.dart';

const double _kDescCardRadius = 24;
const double _kDescShadowBlur = 16;

Widget buildServiceDescriptionHtmlWidget(
  String html, {
  required BuildContext context,
}) {
  final theme = Theme.of(context);
  final isDark = Get.isDarkMode;
  final primary = theme.colorScheme.primary;
  final bodyColor = theme.textTheme.bodyLarge?.color ?? theme.colorScheme.onSurface;
  final mutedColor = isDark ? ThemePalette.darkTextSecondary : ThemePalette.lightTextSecondary;
  final sectionBg = isDark ? Theme.of(context).cardColor : ThemePalette.lightMutedSurface;
  final borderColor = theme.dividerColor;
  final glassBg = isDark
      ? primary.withValues(alpha: 0.12)
      : Colors.white.withValues(alpha: 0.82);
  final onBrand = ThemePalette.foregroundOnBrand(isDark);

  return HtmlWidget(
    html,
    textStyle: robotoRegular.copyWith(
      fontSize: Dimensions.fontSizeDefault,
      color: bodyColor,
      height: 1.55,
    ),
    customStylesBuilder: (element) => buildServiceDescriptionHtmlStyles(
      element,
      primary: primary,
      bodyColor: bodyColor,
      mutedColor: mutedColor,
      sectionBg: sectionBg,
      borderColor: borderColor,
      isDark: isDark,
      glassBg: glassBg,
      onBrand: onBrand,
    ),
    customWidgetBuilder: (element) => _buildCustomWidget(
      element,
      context: context,
      primary: primary,
      bodyColor: bodyColor,
      mutedColor: mutedColor,
      borderColor: borderColor,
      isDark: isDark,
      glassBg: glassBg,
      onBrand: onBrand,
    ),
  );
}

Widget? _buildCustomWidget(
  dom.Element element, {
  required BuildContext context,
  required Color primary,
  required Color bodyColor,
  required Color mutedColor,
  required Color borderColor,
  required bool isDark,
  required Color glassBg,
  required Color onBrand,
}) {
  if (element.classes.contains('pk-steps-h')) {
    final steps = element.children
        .whereType<dom.Element>()
        .where((child) => child.classes.contains('pk-step-card'))
        .map((child) {
          String? imageUrl;
          for (final stepChild in child.children) {
            if (stepChild.classes.contains('pk-step-card-img') || stepChild.localName == 'img') {
              imageUrl = stepChild.attributes['src'];
              break;
            }
          }
          return ServiceOverviewItem(
            title: _childText(child, 'pk-step-card-title'),
            description: _childText(child, 'pk-step-card-text'),
            image: imageUrl,
          );
        })
        .where((item) => (item.title?.trim().isNotEmpty ?? false))
        .toList();

    if (steps.isEmpty) {
      return null;
    }

    return ServiceProcessTimeline(
      items: steps,
      primary: primary,
      bodyColor: bodyColor,
      mutedColor: mutedColor,
    );
  }

  if (element.classes.contains('pk-scroll-h')) {
    return _HorizontalScrollSection(
      element: element,
      primary: primary,
      bodyColor: bodyColor,
      mutedColor: mutedColor,
      borderColor: borderColor,
      isDark: isDark,
      glassBg: glassBg,
      onBrand: onBrand,
    );
  }

  if (element.classes.contains('pk-trust-float')) {
    final badges = element.children
        .where((node) => node.classes.contains('pk-trust-badge'))
        .map((badge) => badge.text.trim())
        .where((text) => text.isNotEmpty)
        .toList();

    if (badges.isEmpty) {
      return null;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: badges
            .map(
              (label) => _TrustBadge(
                label: label,
                primary: primary,
                isDark: isDark,
              ),
            )
            .toList(),
      ),
    );
  }

  if (element.classes.contains('pk-included-grid')) {
    final cards = element.children
        .where((node) => node.classes.contains('pk-included-card'))
        .toList();

    if (cards.isEmpty) {
      return null;
    }

    return Column(
      children: cards
          .map(
            (card) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _IncludedServiceCard(
                title: _childText(card, 'pk-included-title'),
                subtitle: _childText(card, 'pk-included-desc'),
                primary: primary,
                bodyColor: bodyColor,
                mutedColor: mutedColor,
                borderColor: borderColor,
                isDark: isDark,
                glassBg: glassBg,
              ),
            ),
          )
          .toList(),
    );
  }

  if (element.classes.contains('pk-chips')) {
    final chips = element.children
        .where((node) => node.classes.contains('pk-chip'))
        .map((chip) => chip.text.trim())
        .where((text) => text.isNotEmpty)
        .toList();

    if (chips.isEmpty) {
      return null;
    }

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: chips
          .map(
            (label) => _IdealChip(
              label: label,
              primary: primary,
              isDark: isDark,
            ),
          )
          .toList(),
    );
  }

  return null;
}

String _childText(dom.Element parent, String className) {
  for (final child in parent.children) {
    if (child.classes.contains(className)) {
      return child.text.trim();
    }
  }
  return parent.text.trim();
}

class _HorizontalScrollSection extends StatelessWidget {
  final dom.Element element;
  final Color primary;
  final Color bodyColor;
  final Color mutedColor;
  final Color borderColor;
  final bool isDark;
  final Color glassBg;
  final Color onBrand;

  const _HorizontalScrollSection({
    required this.element,
    required this.primary,
    required this.bodyColor,
    required this.mutedColor,
    required this.borderColor,
    required this.isDark,
    required this.glassBg,
    required this.onBrand,
  });

  @override
  Widget build(BuildContext context) {
    final children = element.children.whereType<dom.Element>().toList();
    if (children.isEmpty) {
      return const SizedBox.shrink();
    }

    final isGallery = element.classes.contains('pk-gallery');
    final isRelated = element.classes.contains('pk-related');
    final isStats = element.classes.contains('pk-stats-scroll');

    final height = isGallery
        ? 160.0
        : isRelated
            ? 44.0
            : 96.0;

    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 2),
        itemCount: children.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final child = children[index];
          if (isGallery && child.localName == 'img') {
            return _GalleryImage(
              url: child.attributes['src'] ?? '',
              borderColor: borderColor,
            );
          }
          if (isStats && child.classes.contains('pk-stat-card')) {
            return _StatCard(
              label: _childText(child, 'pk-stat-label'),
              value: _childText(child, 'pk-stat-value'),
              primary: primary,
              bodyColor: bodyColor,
              mutedColor: mutedColor,
              borderColor: borderColor,
              glassBg: glassBg,
              isDark: isDark,
            );
          }
          if (isRelated && child.classes.contains('pk-related-chip')) {
            return _RelatedChip(
              label: child.text.trim(),
              primary: primary,
              isDark: isDark,
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _DescGlassDecoration {
  static BoxDecoration card({
    required Color glassBg,
    required Color borderColor,
    required bool isDark,
  }) {
    return BoxDecoration(
      color: glassBg,
      borderRadius: BorderRadius.circular(_kDescCardRadius),
      border: Border.all(
        color: borderColor.withValues(alpha: isDark ? 0.35 : 0.55),
      ),
      boxShadow: isDark
          ? null
          : [
              BoxShadow(
                color: const Color(0xFF25274D).withValues(alpha: 0.07),
                blurRadius: _kDescShadowBlur,
                offset: const Offset(0, 6),
              ),
            ],
    );
  }
}

class _TrustBadge extends StatelessWidget {
  final String label;
  final Color primary;
  final bool isDark;

  const _TrustBadge({
    required this.label,
    required this.primary,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: isDark ? primary.withValues(alpha: 0.22) : primary.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: primary.withValues(alpha: 0.25)),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: primary.withValues(alpha: 0.12),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.verified_rounded, size: 14, color: primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: robotoMedium.copyWith(
              fontSize: Dimensions.fontSizeSmall,
              color: primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color primary;
  final Color bodyColor;
  final Color mutedColor;
  final Color borderColor;
  final Color glassBg;
  final bool isDark;

  const _StatCard({
    required this.label,
    required this.value,
    required this.primary,
    required this.bodyColor,
    required this.mutedColor,
    required this.borderColor,
    required this.glassBg,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 128,
      padding: const EdgeInsets.all(14),
      decoration: _DescGlassDecoration.card(
        glassBg: glassBg,
        borderColor: borderColor,
        isDark: isDark,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: robotoRegular.copyWith(
              fontSize: Dimensions.fontSizeSmall,
              color: mutedColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: robotoBold.copyWith(
              fontSize: Dimensions.fontSizeLarge,
              color: primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _GalleryImage extends StatelessWidget {
  final String url;
  final Color borderColor;

  const _GalleryImage({required this.url, required this.borderColor});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(_kDescCardRadius),
      child: SizedBox(
        width: 220,
        child: CustomImage(
          image: url,
          placeholder: Images.servicePlaceholder,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

class _IncludedServiceCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color primary;
  final Color bodyColor;
  final Color mutedColor;
  final Color borderColor;
  final bool isDark;
  final Color glassBg;

  const _IncludedServiceCard({
    required this.title,
    required this.subtitle,
    required this.primary,
    required this.bodyColor,
    required this.mutedColor,
    required this.borderColor,
    required this.isDark,
    required this.glassBg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: _DescGlassDecoration.card(
        glassBg: glassBg,
        borderColor: borderColor,
        isDark: isDark,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: context.customThemeColors.success.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.check_rounded,
              size: 18,
              color: context.customThemeColors.success,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: robotoMedium.copyWith(
                    fontSize: Dimensions.fontSizeDefault,
                    color: bodyColor,
                  ),
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: robotoRegular.copyWith(
                      fontSize: Dimensions.fontSizeSmall,
                      color: mutedColor,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IdealChip extends StatelessWidget {
  final String label;
  final Color primary;
  final bool isDark;

  const _IdealChip({
    required this.label,
    required this.primary,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isDark ? primary.withValues(alpha: 0.18) : primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: primary.withValues(alpha: 0.2)),
      ),
      child: Text(
        label,
        style: robotoMedium.copyWith(
          fontSize: Dimensions.fontSizeExtraSmall,
          color: primary,
        ),
      ),
    );
  }
}

class _RelatedChip extends StatelessWidget {
  final String label;
  final Color primary;
  final bool isDark;

  const _RelatedChip({
    required this.label,
    required this.primary,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? primary.withValues(alpha: 0.15) : Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: primary.withValues(alpha: 0.22)),
      ),
      child: Text(
        label,
        style: robotoMedium.copyWith(
          fontSize: Dimensions.fontSizeSmall,
          color: primary,
        ),
      ),
    );
  }
}
