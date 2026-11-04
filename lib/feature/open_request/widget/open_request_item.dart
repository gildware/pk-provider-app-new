import 'package:get/get.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';

class OpenRequestItem extends StatelessWidget {
  final OpenRequestModel item;
  const OpenRequestItem({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).textTheme.bodyLarge?.color;
    final muted = onSurface?.withValues(alpha: 0.52);
    final primary = context.adaptivePrimaryColor;

    return GetBuilder<OpenRequestController>(
      builder: (controller) {
        final submitting = controller.submittingId == item.id;
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final cardColor = ThemePalette.mutedSurface(isDark);
        final categoryLine = [
          if (item.categoryName.isNotEmpty && item.categoryName != '—') item.categoryName,
          if (item.subcategoryName.isNotEmpty && item.subcategoryName != '—' && item.subcategoryName != item.title)
            item.subcategoryName,
        ].join(' · ');
        final location = [
          if (item.areaName.isNotEmpty && item.areaName != '—') item.areaName,
          if (item.zoneName.isNotEmpty && item.zoneName != '—' && item.zoneName != item.areaName)
            item.zoneName,
        ].join(' · ');

        return Container(
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: Theme.of(context).hintColor.withValues(alpha: 0.22),
            ),
          ),
          margin: const EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSizeSmall,
            vertical: 4,
          ),
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      item.title,
                      style: robotoBold.copyWith(
                        fontSize: Dimensions.fontSizeLarge,
                        color: onSurface,
                        height: 1.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: _JobStatusBadge(interested: item.interested, isDark: isDark),
                  ),
                ],
              ),
              if (categoryLine.isNotEmpty || (item.estimatedValueLabel ?? '').isNotEmpty) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    if (categoryLine.isNotEmpty)
                      Flexible(
                        child: _Tag(
                          text: categoryLine,
                          foreground: primary,
                          background: primary.withValues(alpha: isDark ? 0.18 : 0.1),
                        ),
                      ),
                    if ((item.estimatedValueLabel ?? '').isNotEmpty) ...[
                      if (categoryLine.isNotEmpty) const SizedBox(width: 8),
                      Text(
                        item.estimatedValueLabel!,
                        style: robotoBold.copyWith(
                          fontSize: Dimensions.fontSizeDefault,
                          color: primary,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
              if (location.isNotEmpty || (item.estimatedLabel ?? '').isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (location.isNotEmpty)
                      _FactChip(
                        icon: Icons.location_on_outlined,
                        label: location,
                        color: onSurface,
                        iconColor: primary,
                      ),
                    if ((item.estimatedLabel ?? '').isNotEmpty)
                      _FactChip(
                        icon: Icons.schedule_outlined,
                        label: item.estimatedLabel!,
                        color: onSurface,
                        iconColor: primary,
                      ),
                  ],
                ),
              ],
              if ((item.additionalDetails ?? '').isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: ReadMoreText(
                    item.additionalDetails!,
                    trimCollapsedText: ' ${'view_more'.tr}',
                    trimExpandedText: ' ${'view_less'.tr}',
                    trimMode: TrimMode.Line,
                    trimLines: 2,
                    style: robotoRegular.copyWith(
                      fontSize: Dimensions.fontSizeSmall,
                      color: muted,
                      height: 1.35,
                    ),
                    textAlign: TextAlign.start,
                    moreStyle: robotoBold.copyWith(
                      fontSize: Dimensions.fontSizeSmall,
                      color: primary,
                    ),
                    lessStyle: robotoBold.copyWith(
                      fontSize: Dimensions.fontSizeSmall,
                      color: primary,
                    ),
                  ),
                ),
              const SizedBox(height: 10),
              if (item.interested)
                CustomButton(
                  btnTxt: 'revoke_interest'.tr,
                  height: 32,
                  radius: 6,
                  fontSize: Dimensions.fontSizeSmall,
                  isLoading: submitting,
                  transparent: true,
                  showBorder: true,
                  onPressed: submitting ? null : () => controller.confirmWithdrawInterest(item),
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        btnTxt: 'reject'.tr,
                        height: 32,
                        radius: 6,
                        fontSize: Dimensions.fontSizeSmall,
                        color: Theme.of(context).colorScheme.error,
                        isLoading: submitting,
                        onPressed: submitting ? null : () => controller.confirmRejectJob(item),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: CustomButton(
                        btnTxt: 'im_interested'.tr,
                        height: 32,
                        radius: 6,
                        fontSize: Dimensions.fontSizeSmall,
                        isLoading: submitting,
                        onPressed: submitting ? null : () => controller.confirmExpressInterest(item),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

class _JobStatusBadge extends StatelessWidget {
  final bool interested;
  final bool isDark;
  const _JobStatusBadge({required this.interested, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final Color foreground;
    final Color background;
    final Color border;
    final Color dot;
    final String label;

    if (interested) {
      label = 'already_interested'.tr;
      foreground = isDark ? const Color(0xFF6EE7B7) : const Color(0xFF047857);
      background = isDark ? const Color(0xFF022C22) : const Color(0xFFECFDF5);
      border = isDark ? const Color(0xFF065F46) : const Color(0xFFA7F3D0);
      dot = isDark ? const Color(0xFF34D399) : const Color(0xFF10B981);
    } else {
      label = 'pending'.tr;
      foreground = isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309);
      background = isDark ? const Color(0xFF451A03) : const Color(0xFFFFFBEB);
      border = isDark ? const Color(0xFF92400E) : const Color(0xFFFDE68A);
      dot = isDark ? const Color(0xFFFBBF24) : const Color(0xFFF59E0B);
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(7, 4, 8, 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: dot,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: robotoBold.copyWith(
              fontSize: 10,
              color: foreground,
              letterSpacing: 0.2,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String text;
  final Color foreground;
  final Color background;
  final bool bold;
  const _Tag({
    required this.text,
    required this.foreground,
    required this.background,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: (bold ? robotoBold : robotoMedium).copyWith(
          fontSize: Dimensions.fontSizeSmall - 1,
          color: foreground,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _FactChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final Color iconColor;
  const _FactChip({
    required this.icon,
    required this.label,
    required this.iconColor,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).hintColor.withValues(alpha: 0.16),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 4),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 170),
            child: Text(
              label,
              style: robotoBold.copyWith(
                fontSize: Dimensions.fontSizeSmall,
                color: color,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
