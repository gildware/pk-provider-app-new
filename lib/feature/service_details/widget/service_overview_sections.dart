import 'package:panun_kaergar_provider/feature/service_details/model/service_overview_content_model.dart';
import 'package:panun_kaergar_provider/feature/service_details/widget/service_process_timeline.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:get/get.dart';

class ServiceOverviewSections extends StatelessWidget {
  final ServiceOverviewContent content;

  static const double _sectionGap = 16;
  static const double _titleGap = 8;

  const ServiceOverviewSections({super.key, required this.content});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final bodyColor = theme.textTheme.bodyLarge?.color ?? theme.colorScheme.onSurface;
    final mutedColor = Get.isDarkMode
        ? ThemePalette.darkTextSecondary
        : ThemePalette.lightTextSecondary;
    final isDark = Get.isDarkMode;

    final sections = <Widget>[];

    void addSection(Widget section) {
      if (sections.isNotEmpty) {
        sections.add(const SizedBox(height: _sectionGap));
      }
      sections.add(section);
    }

    if (content.whyChoose?.items.isNotEmpty ?? false) {
      addSection(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionTitle('Why choose this service'),
            const SizedBox(height: _titleGap),
            _WhyChooseGrid(
              items: content.whyChoose!.items,
              mutedColor: mutedColor,
              isDark: isDark,
            ),
          ],
        ),
      );
    }

    if (content.serviceProcess?.hasItems ?? false) {
      addSection(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionTitle(
              content.serviceProcess!.title.isNotEmpty
                  ? content.serviceProcess!.title
                  : 'Installation Process',
            ),
            const SizedBox(height: _titleGap),
            ServiceProcessTimeline(
              items: content.serviceProcess!.items,
              primary: primary,
              bodyColor: bodyColor,
              mutedColor: mutedColor,
            ),
          ],
        ),
      );
    }

    if (content.perfectFor?.hasItems ?? false) {
      addSection(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionTitle(
              content.perfectFor!.title.isNotEmpty
                  ? content.perfectFor!.title
                  : 'Perfect For',
            ),
            const SizedBox(height: _titleGap),
            _PerfectForChips(
              items: content.perfectFor!.items,
              primary: primary,
              isDark: isDark,
            ),
          ],
        ),
      );
    }

    if ((content.whatsIncluded?.hasItems ?? false) ||
        (content.whatsNotIncluded?.hasItems ?? false) ||
        (content.goodToKnow?.hasItems ?? false)) {
      addSection(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (content.whatsIncluded?.hasItems ?? false) ...[
              _InfoListCard(
                title: content.whatsIncluded!.title.isNotEmpty
                    ? content.whatsIncluded!.title
                    : "What's Included",
                items: content.whatsIncluded!.items,
                variant: _InfoCardVariant.positive,
                bodyColor: bodyColor,
                mutedColor: mutedColor,
                isDark: isDark,
              ),
              if ((content.whatsNotIncluded?.hasItems ?? false) ||
                  (content.goodToKnow?.hasItems ?? false))
                const SizedBox(height: 12),
            ],
            if (content.whatsNotIncluded?.hasItems ?? false) ...[
              _InfoListCard(
                title: content.whatsNotIncluded!.title.isNotEmpty
                    ? content.whatsNotIncluded!.title
                    : 'Not Included',
                items: content.whatsNotIncluded!.items,
                variant: _InfoCardVariant.negative,
                bodyColor: bodyColor,
                mutedColor: mutedColor,
                isDark: isDark,
              ),
              if (content.goodToKnow?.hasItems ?? false) const SizedBox(height: 12),
            ],
            if (content.goodToKnow?.hasItems ?? false)
              _InfoListCard(
                title: content.goodToKnow!.title.isNotEmpty
                    ? content.goodToKnow!.title
                    : 'Good To Know',
                items: content.goodToKnow!.items,
                variant: _InfoCardVariant.tips,
                bodyColor: bodyColor,
                mutedColor: mutedColor,
                isDark: isDark,
              ),
          ],
        ),
      );
    }

    final termsAndConditions = content.resolvedTermsAndConditions;
    if (termsAndConditions?.hasItems ?? false) {
      addSection(
        _InfoListCard(
          title: termsAndConditions!.title.isNotEmpty
              ? termsAndConditions.title
              : 'Terms & Conditions',
          items: termsAndConditions.items,
          variant: _InfoCardVariant.neutral,
          bodyColor: bodyColor,
          mutedColor: mutedColor,
          isDark: isDark,
          headerIcon: Icons.gavel_rounded,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: sections,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
    );
  }
}

class _WhyChooseGrid extends StatelessWidget {
  final List<ServiceOverviewWhyItem> items;
  final Color mutedColor;
  final bool isDark;

  const _WhyChooseGrid({
    required this.items,
    required this.mutedColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 6,
        crossAxisSpacing: 8,
        mainAxisExtent: 68,
      ),
      itemBuilder: (context, index) {
        return _WhyChooseCard(
          item: items[index],
          mutedColor: mutedColor,
          isDark: isDark,
        );
      },
    );
  }
}

class _WhyChooseCard extends StatelessWidget {
  final ServiceOverviewWhyItem item;
  final Color mutedColor;
  final bool isDark;

  const _WhyChooseCard({
    required this.item,
    required this.mutedColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final accent = serviceOverviewAccentColor(
      item.color,
      Theme.of(context).colorScheme.primary,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: isDark ? 0.14 : 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withValues(alpha: 0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(serviceOverviewIconData(item.icon), color: accent, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  item.title ?? '',
                  style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeExtraSmall),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          if (item.description?.trim().isNotEmpty ?? false) ...[
            const SizedBox(height: 4),
            Text(
              item.description!,
              style: robotoRegular.copyWith(
                fontSize: 10,
                color: mutedColor,
                height: 1.2,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}

class _PerfectForChips extends StatelessWidget {
  final List<ServiceOverviewItem> items;
  final Color primary;
  final bool isDark;

  const _PerfectForChips({
    required this.items,
    required this.primary,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: items.map((item) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: isDark ? Colors.white.withValues(alpha: 0.06) : const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(serviceOverviewIconData(item.icon), size: 12, color: mutedIcon(primary)),
              const SizedBox(width: 4),
              Text(
                item.text ?? item.title ?? '',
                style: robotoMedium.copyWith(
                  fontSize: Dimensions.fontSizeExtraSmall,
                  color: bodyText(context),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Color mutedIcon(Color primary) => primary;

  Color bodyText(BuildContext context) =>
      Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black87;
}

enum _InfoCardVariant { positive, negative, neutral, tips }

class _InfoListCard extends StatelessWidget {
  final String title;
  final List<ServiceOverviewItem> items;
  final _InfoCardVariant variant;
  final Color bodyColor;
  final Color mutedColor;
  final bool isDark;
  final IconData? headerIcon;

  const _InfoListCard({
    required this.title,
    required this.items,
    required this.variant,
    required this.bodyColor,
    required this.mutedColor,
    required this.isDark,
    this.headerIcon,
  });

  @override
  Widget build(BuildContext context) {
    final accent = switch (variant) {
      _InfoCardVariant.positive => context.customThemeColors.success,
      _InfoCardVariant.negative => context.customThemeColors.error,
      _InfoCardVariant.neutral => isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
      _InfoCardVariant.tips => isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706),
    };
    final headerIconData = headerIcon ?? switch (variant) {
      _InfoCardVariant.positive => Icons.check_circle_rounded,
      _InfoCardVariant.negative => Icons.cancel_rounded,
      _InfoCardVariant.neutral => Icons.info_outline_rounded,
      _InfoCardVariant.tips => Icons.lightbulb_outline_rounded,
    };
    final lineIcon = switch (variant) {
      _InfoCardVariant.positive => Icons.check_rounded,
      _InfoCardVariant.negative => Icons.close_rounded,
      _InfoCardVariant.neutral => Icons.info_outline_rounded,
      _InfoCardVariant.tips => Icons.circle_rounded,
    };

    IconData itemIcon(ServiceOverviewItem item) {
      if (item.icon?.trim().isNotEmpty ?? false) {
        return serviceOverviewIconData(item.icon);
      }
      return lineIcon;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: switch (variant) {
          _InfoCardVariant.tips => isDark
              ? const Color(0xFFFBBF24).withValues(alpha: 0.12)
              : const Color(0xFFFFFBEB),
          _ => accent.withValues(alpha: isDark ? 0.12 : 0.06),
        },
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: isDark ? 0.24 : 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(headerIconData, size: 18, color: accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    itemIcon(item),
                    size: 16,
                    color: accent,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.title ?? item.text ?? '',
                      style: robotoRegular.copyWith(
                        fontSize: Dimensions.fontSizeSmall,
                        color: bodyColor,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
