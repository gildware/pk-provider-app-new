import 'package:panun_kaergar_provider/util/core_export.dart';
import 'package:get/get.dart';

class ServiceFaqTile extends StatefulWidget {
  final String question;
  final String answer;

  const ServiceFaqTile({
    super.key,
    required this.question,
    required this.answer,
  });

  @override
  State<ServiceFaqTile> createState() => _ServiceFaqTileState();
}

class _ServiceFaqTileState extends State<ServiceFaqTile>
    with SingleTickerProviderStateMixin {
  static const _animationDuration = Duration(milliseconds: 320);

  late final AnimationController _controller;
  late final Animation<double> _expandAnimation;
  late final Animation<double> _iconTurns;

  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: _animationDuration,
      vsync: this,
    );
    _expandAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
      reverseCurve: Curves.easeInOutCubic,
    );
    _iconTurns = Tween<double>(begin: 0, end: 0.5).animate(_expandAnimation);

    final dynamic storedState = PageStorage.of(context).readState(context);
    _isExpanded = storedState is bool ? storedState : false;
    if (_isExpanded) {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
      PageStorage.of(context).writeState(context, _isExpanded);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bodyColor = theme.textTheme.bodyLarge?.color;
    final questionColor = bodyColor ?? theme.colorScheme.onSurface;
    final answerColor = questionColor.withValues(alpha: 0.72);
    final borderColor = theme.dividerColor.withValues(alpha: Get.isDarkMode ? 0.45 : 0.35);
    final expandedFill = Get.isDarkMode
        ? theme.colorScheme.primary.withValues(alpha: 0.08)
        : theme.colorScheme.primary.withValues(alpha: 0.04);

    return AnimatedContainer(
      duration: _animationDuration,
      curve: Curves.easeInOutCubic,
      margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
      decoration: BoxDecoration(
        color: _isExpanded
            ? expandedFill
            : (Get.isDarkMode
                ? Theme.of(context).cardColor
                : theme.cardColor),
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        border: Border.all(
          color: _isExpanded
              ? theme.colorScheme.primary.withValues(alpha: 0.28)
              : borderColor,
        ),
        boxShadow: Get.isDarkMode || _isExpanded
            ? null
            : [
                BoxShadow(
                  color: context.adaptivePrimaryColor.withValues(alpha: 0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _toggle,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Dimensions.paddingSizeDefault,
                  vertical: Dimensions.paddingSizeSmall + 2,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        widget.question,
                        style: robotoMedium.copyWith(
                          fontSize: Dimensions.fontSizeDefault,
                          height: 1.4,
                          color: _isExpanded
                              ? theme.colorScheme.primary
                              : questionColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: Dimensions.paddingSizeSmall),
                    RotationTransition(
                      turns: _iconTurns,
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 22,
                        color: _isExpanded
                            ? theme.colorScheme.primary
                            : questionColor.withValues(alpha: 0.55),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizeTransition(
            sizeFactor: _expandAnimation,
            axisAlignment: -1,
            child: FadeTransition(
              opacity: _expandAnimation,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  Dimensions.paddingSizeDefault,
                  0,
                  Dimensions.paddingSizeDefault,
                  Dimensions.paddingSizeDefault,
                ),
                child: Text(
                  widget.answer,
                  style: robotoRegular.copyWith(
                    fontSize: Dimensions.fontSizeSmall,
                    height: 1.55,
                    color: answerColor,
                  ),
                  textAlign: TextAlign.start,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
