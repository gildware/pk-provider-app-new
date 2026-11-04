import 'package:get/get.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';

class ModernSignInView extends StatefulWidget {
  final TextEditingController phoneController;
  final FocusNode phoneFocusNode;
  final String? Function(String?)? phoneValidator;
  final VoidCallback onContinue;
  final bool isLoading;
  final String headline;
  final String subtitle;
  final String continueLabel;
  final bool showBackButton;
  final VoidCallback? onBack;
  final bool showGuestButton;
  final VoidCallback? onGuest;
  final Widget? fieldsBetweenPhoneAndCta;
  final Widget? belowGuest;
  final Widget? logo;
  final String heroAsset;
  final String heroCompactAsset;

  const ModernSignInView({
    super.key,
    required this.phoneController,
    required this.phoneFocusNode,
    required this.onContinue,
    required this.isLoading,
    required this.headline,
    required this.subtitle,
    required this.continueLabel,
    this.phoneValidator,
    this.showBackButton = false,
    this.onBack,
    this.showGuestButton = false,
    this.onGuest,
    this.fieldsBetweenPhoneAndCta,
    this.belowGuest,
    this.logo,
    required this.heroAsset,
    required this.heroCompactAsset,
  });

  @override
  State<ModernSignInView> createState() => _ModernSignInViewState();
}

class _ModernSignInViewState extends State<ModernSignInView> with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const double _heroAspectRatio = 1276 / 1024;
  static const double _heroMaxHeightFactor = 0.36;
  static const double _heroMinHeight = 220.0;
  static const double _sheetOverlap = 40.0;
  static const double _sheetTopRadius = 22.0;
  static const double _logoSpacing = 12.0;
  static const double _logoBottomSpacing = 28.0;

  late final AnimationController _entryController;
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _phoneFieldKey = GlobalKey();
  bool _phoneFocused = false;
  double _baselineHeight = 0;

  bool _isKeyboardOpen(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    if (_baselineHeight <= 0) {
      return false;
    }
    return _baselineHeight - height > 80;
  }

  void _updateBaselineHeight(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    if (_baselineHeight <= 0 || (!_phoneFocused && MediaQuery.viewInsetsOf(context).bottom == 0)) {
      _baselineHeight = height;
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _entryController = AnimationController(vsync: this, duration: const Duration(milliseconds: 500))..forward();
    widget.phoneController.addListener(_onPhoneChanged);
    widget.phoneFocusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.phoneController.removeListener(_onPhoneChanged);
    widget.phoneFocusNode.removeListener(_onFocusChanged);
    _scrollController.dispose();
    _entryController.dispose();
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    if (!mounted) {
      return;
    }
    if (!_phoneFocused && MediaQuery.viewInsetsOf(context).bottom == 0) {
      _baselineHeight = MediaQuery.sizeOf(context).height;
    }
    setState(() {});
  }

  void _onPhoneChanged() => setState(() {});

  void _onFocusChanged() {
    final focused = widget.phoneFocusNode.hasFocus;
    if (_phoneFocused != focused) {
      setState(() => _phoneFocused = focused);
    }
    if (!focused && MediaQuery.viewInsetsOf(context).bottom == 0) {
      _baselineHeight = MediaQuery.sizeOf(context).height;
    }
  }

  bool get _phoneValid => widget.phoneController.text.trim().length == 10;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final hint = theme.hintColor;
    final isDark = theme.brightness == Brightness.dark;
    final surfaceColor = theme.colorScheme.surface;
    final media = MediaQuery.of(context);
    final topInset = media.padding.top;
    final bottomInset = media.padding.bottom;
    _updateBaselineHeight(context);
    final keyboardOpen = _isKeyboardOpen(context);
    final naturalHeroHeight = media.size.width * _heroAspectRatio;
    final maxHeroHeight = media.size.height * _heroMaxHeightFactor;
    final heroHeight = keyboardOpen ? 72.0 : naturalHeroHeight.clamp(_heroMinHeight, maxHeroHeight);

    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          height: heroHeight,
          width: double.infinity,
          child: ClipRect(
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: Image.asset(
                    keyboardOpen ? widget.heroCompactAsset : widget.heroAsset,
                    key: ValueKey(keyboardOpen),
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                    width: double.infinity,
                    height: heroHeight,
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        surfaceColor.withValues(alpha: keyboardOpen ? 0.5 : 0.4),
                        surfaceColor,
                      ],
                      stops: keyboardOpen ? const [0.0, 0.7, 1.0] : const [0.72, 0.94, 1.0],
                    ),
                  ),
                ),
                if (widget.showBackButton)
                  Positioned(
                    top: topInset + 8,
                    left: 8,
                    child: Material(
                      color: Colors.white.withValues(alpha: 0.92),
                      shape: const CircleBorder(),
                      elevation: 2,
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: widget.onBack,
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Icon(Icons.arrow_back_ios_new, size: 16, color: primary),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Expanded(
          child: ColoredBox(
            color: theme.colorScheme.surface,
            child: Transform.translate(
                  offset: const Offset(0, -_sheetOverlap),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(_sheetTopRadius)),
                      border: Border(
                        top: BorderSide(color: hint.withValues(alpha: 0.35)),
                        left: BorderSide(color: hint.withValues(alpha: 0.35)),
                        right: BorderSide(color: hint.withValues(alpha: 0.35)),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 12,
                          offset: const Offset(0, -2),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + bottomInset),
                      child: _buildFormContent(
                        context: context,
                        theme: theme,
                        primary: primary,
                        hint: hint,
                        isDark: isDark,
                      ),
                    ),
                  ),
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildFormContent({
    required BuildContext context,
    required ThemeData theme,
    required Color primary,
    required Color hint,
    required bool isDark,
  }) {
    final phoneLength = widget.phoneController.text.trim().length;
    final showBottomActions = widget.belowGuest != null;

    return Column(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
            behavior: HitTestBehavior.translucent,
            child: SingleChildScrollView(
            controller: _scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            physics: const ClampingScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 8),
            child: _fade(
              delay: 0.05,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: _logoSpacing),
                  _fade(
                    delay: 0.08,
                    child: _LogoBadge(logo: widget.logo),
                  ),
                  const SizedBox(height: _logoBottomSpacing),
                  _fade(
                    delay: 0.12,
                    child: _SingleLineFittedText(
                      text: widget.headline,
                      textAlign: TextAlign.center,
                      style: robotoBold.copyWith(
                        fontSize: Dimensions.fontSizeExtraLarge,
                        height: 1.2,
                        letterSpacing: -0.3,
                        color: isDark ? theme.colorScheme.onSurface : primary,
                      ),
                    ),
                  ),
                  if (widget.subtitle.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    _fade(
                      delay: 0.14,
                      child: _SingleLineFittedText(
                        text: widget.subtitle,
                        textAlign: TextAlign.center,
                        style: robotoRegular.copyWith(
                          fontSize: Dimensions.fontSizeDefault,
                          color: hint,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  _PhoneFieldHelper(
                    phoneLength: phoneLength,
                    hint: hint,
                  ),
                  const SizedBox(height: 6),
                  _fade(
                    delay: 0.18,
                    child: KeyedSubtree(
                      key: _phoneFieldKey,
                      child: _PhoneField(
                        controller: widget.phoneController,
                        focusNode: widget.phoneFocusNode,
                        validator: widget.phoneValidator,
                        primary: primary,
                        hint: hint,
                      ),
                    ),
                  ),
                  if (widget.fieldsBetweenPhoneAndCta != null) ...[
                    const SizedBox(height: 12),
                    widget.fieldsBetweenPhoneAndCta!,
                  ],
                  const SizedBox(height: 12),
                  _fade(
                    delay: 0.22,
                    child: _ContinueButton(
                      label: widget.continueLabel,
                      enabled: _phoneValid && !widget.isLoading,
                      isLoading: widget.isLoading,
                      primary: primary,
                      onPressed: widget.onContinue,
                    ),
                  ),
                  if (showBottomActions) ...[
                    const SizedBox(height: 12),
                    widget.belowGuest!,
                  ],
                ],
              ),
            ),
          ),
          ),
        ),
      ],
    );
  }

  Widget _fade({required double delay, required Widget child}) {
    return AnimatedBuilder(
      animation: _entryController,
      builder: (context, _) {
        final t = Curves.easeOut.transform(
          (_entryController.value - delay).clamp(0.0, 1.0) / (1.0 - delay),
        );
        return Opacity(
          opacity: t,
          child: Transform.translate(offset: Offset(0, 10 * (1 - t)), child: child),
        );
      },
    );
  }
}

class _SingleLineFittedText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final TextAlign textAlign;

  const _SingleLineFittedText({
    required this.text,
    required this.style,
    this.textAlign = TextAlign.center,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.center,
        child: Text(
          text,
          textAlign: textAlign,
          maxLines: 1,
          style: style,
        ),
      ),
    );
  }
}

class _LogoBadge extends StatelessWidget {
  final Widget? logo;
  const _LogoBadge({this.logo});

  @override
  Widget build(BuildContext context) {
    return logo ??
        MobileAppIconHelper.loginLogo(
          width: Dimensions.loginPageLogoWidth,
          height: Dimensions.loginPageLogoHeight,
          fit: BoxFit.contain,
          useHero: false,
        );
  }
}

class _PhoneField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String? Function(String?)? validator;
  final Color primary;
  final Color hint;

  const _PhoneField({
    required this.controller,
    required this.focusNode,
    required this.primary,
    required this.hint,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      validator: validator,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.done,
      textAlign: TextAlign.start,
      style: robotoMedium.copyWith(fontSize: 18, letterSpacing: 0.4),
      inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
      decoration: InputDecoration(
        hintText: 'ten_digit_mobile_number'.tr,
        hintStyle: robotoRegular.copyWith(fontSize: 15, color: hint.withValues(alpha: 0.65)),
        filled: true,
        fillColor: Theme.of(context).colorScheme.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: hint.withValues(alpha: 0.55)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFF76767)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFF76767), width: 1.5),
        ),
        suffixIcon: controller.text.isNotEmpty
            ? IconButton(
                onPressed: () {
                  controller.clear();
                  focusNode.requestFocus();
                },
                icon: Icon(Icons.cancel, size: 18, color: hint.withValues(alpha: 0.7)),
              )
            : null,
      ),
      onEditingComplete: () => focusNode.unfocus(),
      onTapOutside: (_) => focusNode.unfocus(),
    );
  }
}

class _ContinueButton extends StatelessWidget {
  final String label;
  final bool enabled;
  final bool isLoading;
  final Color primary;
  final VoidCallback onPressed;

  const _ContinueButton({
    required this.label,
    required this.enabled,
    required this.isLoading,
    required this.primary,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bg = enabled || isLoading
        ? primary
        : (isDark
            ? theme.colorScheme.onSurface.withValues(alpha: 0.08)
            : primary.withValues(alpha: 0.12));
    final fg = enabled || isLoading
        ? Colors.white
        : (isDark
            ? theme.colorScheme.onSurface.withValues(alpha: 0.45)
            : primary.withValues(alpha: 0.5));
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: TextButton(
        onPressed: (enabled && !isLoading) ? onPressed : null,
        style: TextButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          disabledBackgroundColor: bg,
          disabledForegroundColor: fg,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: isLoading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : Text(label, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault, color: fg)),
      ),
    );
  }
}

class _PhoneFieldHelper extends StatelessWidget {
  final int phoneLength;
  final Color hint;

  const _PhoneFieldHelper({
    required this.phoneLength,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    final String text;
    if (phoneLength > 0 && phoneLength < 10) {
      text = '$phoneLength/10';
    } else {
      return const SizedBox.shrink();
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        textAlign: TextAlign.left,
        style: robotoRegular.copyWith(
          fontSize: Dimensions.fontSizeSmall,
          color: hint.withValues(alpha: phoneLength > 0 && phoneLength < 10 ? 0.85 : 0.75),
          height: 1.4,
        ),
      ),
    );
  }
}