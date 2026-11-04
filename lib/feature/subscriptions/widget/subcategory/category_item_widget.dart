import 'package:panun_kaergar_provider/helper/extension_helper.dart';
import 'package:panun_kaergar_provider/util/dimensions.dart';
import 'package:panun_kaergar_provider/util/styles.dart';
import 'package:flutter/material.dart';

class CategoryItemWidget extends StatelessWidget {
  final String categoryName;
  final bool isSelected;
  final VoidCallback onTap;
  final int count;
  const CategoryItemWidget({
    super.key,
    required this.categoryName,
    required this.isSelected,
    required this.onTap,
    this.count = 0,
  });

  @override
  Widget build(BuildContext context) {
    final selectedColor = context.tabSelectedColor;
    final unselectedColor = Theme.of(context).textTheme.bodyLarge!.color?.withValues(alpha: 0.7);

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                categoryName,
                style: robotoMedium.copyWith(
                  color: isSelected ? selectedColor : unselectedColor,
                  fontSize: Dimensions.fontSizeDefault,
                ),
              ),
              if (count > 0) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? selectedColor
                        : Theme.of(context).hintColor.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    count > 99 ? '99+' : count.toString(),
                    style: robotoMedium.copyWith(
                      fontSize: Dimensions.fontSizeExtraSmall,
                      color: isSelected
                          ? Colors.white
                          : Theme.of(context).textTheme.bodyLarge!.color?.withValues(alpha: 0.75),
                    ),
                  ),
                ),
              ],
            ],
          ),
          isSelected ? SizedBox(height: Dimensions.paddingSizeExtraSmall) : SizedBox.shrink(),
          isSelected
              ? Container(
                  height: 1,
                  width: _underlineWidth(context),
                  color: selectedColor,
                )
              : const SizedBox(),
        ],
        ),
      ),
    );
  }

  double _underlineWidth(BuildContext context) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: categoryName,
        style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    double width = textPainter.size.width;
    if (count > 0) {
      final badgeLabel = count > 99 ? '99+' : count.toString();
      final badgePainter = TextPainter(
        text: TextSpan(
          text: badgeLabel,
          style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeExtraSmall),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      width += 6 + badgePainter.size.width + 12;
    }
    return width;
  }
}
