import 'package:panun_kaergar_provider/util/core_export.dart';

class TopCardItem extends StatelessWidget {
  final Color cardColor;
  final String amount;
  final String title;
  final double? height;
  final String iconData;
  final Color? curveColor;
  const TopCardItem({super.key,this.curveColor,required this.amount,required this.title,required this.cardColor,this.height,required this.iconData});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: height,
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(12, 10, 10, 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
          color: cardColor,
        ),
        child: Stack(
          children: [
            if (curveColor != null)
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: Container(
                  width: MediaQuery.of(context).size.width * .18,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.only(
                      bottomRight: Radius.circular(280),
                      bottomLeft: Radius.circular(50),
                      topLeft: Radius.circular(50),
                    ),
                    color: curveColor!.withValues(alpha: 0.35),
                  ),
                ),
              ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        amount,
                        style: robotoBold.copyWith(
                          fontSize: Dimensions.fontSizeExtraLarge,
                          color: light.cardColor,
                          height: 1.15,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Image.asset(
                      iconData,
                      height: 30,
                      width: 30,
                      color: light.cardColor.withValues(alpha: 0.95),
                      colorBlendMode: BlendMode.srcIn,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Flexible(
                  child: Text(
                    title,
                    style: robotoMedium.copyWith(
                      fontSize: Dimensions.fontSizeSmall,
                      color: light.cardColor,
                      height: 1.2,
                    ),
                    textDirection: TextDirection.ltr,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
