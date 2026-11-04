import 'package:panun_kaergar_provider/util/core_export.dart';

class ProgressBar extends StatelessWidget {
  final String title;
  final double percent;
  final Color color;
  final bool compact;
  const ProgressBar({
    super.key,
    required this.title,
    required this.percent,
    required this.color,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: compact ? 2 : 3),
      child: Row(
        children: [
          SizedBox(
            width: compact ? 88 : 120,
            child: Text(
              title,
              style: robotoLight.copyWith(
                fontSize: compact ? Dimensions.fontSizeSmall : Dimensions.fontSizeDefault,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(width: compact ? Dimensions.paddingSizeSmall : Dimensions.paddingSizeLarge),
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(15)),
              child: LinearProgressIndicator(
                minHeight: compact ? 4 : 6,
                value: percent,
                valueColor: AlwaysStoppedAnimation<Color>(color),
                backgroundColor: const Color(0xFFEAEAEA),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
