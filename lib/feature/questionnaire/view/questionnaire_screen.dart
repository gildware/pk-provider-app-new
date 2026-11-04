import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:get/get.dart';
import 'package:panun_kaergar_provider/feature/questionnaire/widgets/questionnaire_success_dialog.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';

class QuestionnaireScreen extends StatefulWidget {
  const QuestionnaireScreen({super.key});

  @override
  State<QuestionnaireScreen> createState() => _QuestionnaireScreenState();
}

class _QuestionnaireScreenState extends State<QuestionnaireScreen> {
  @override
  void initState() {
    super.initState();
    // Defer so GetX update() is not called during the route build phase.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Get.find<QuestionnaireController>().prepareFlow();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Text(
          trLabel('questionnaire_title'),
          style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Theme.of(context).cardColor,
        foregroundColor: Theme.of(context).textTheme.bodyLarge?.color,
      ),
      body: GetBuilder<QuestionnaireController>(builder: (controller) {
        if (!controller.flowReady) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.steps.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
              child: Text(
                trLabel('questionnaire_no_steps'),
                textAlign: TextAlign.center,
                style: robotoRegular.copyWith(color: Theme.of(context).hintColor),
              ),
            ),
          );
        }

        final step = controller.steps[controller.stepIndex];
        final progress = (controller.stepIndex + 1) / controller.steps.length;
        final selected = controller.selectedValues(step.id).map((e) => e.toString()).toSet();
        final showEmergencyText =
            step.id == 'emergency_off_day' && selected.contains('yes');
        final showOtherText = controller.isOtherSelected(step);

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Dimensions.paddingSizeDefault,
                Dimensions.paddingSizeSmall,
                Dimensions.paddingSizeDefault,
                Dimensions.paddingSizeSmall,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          step.section.toUpperCase(),
                          style: robotoMedium.copyWith(
                            fontSize: Dimensions.fontSizeExtraSmall,
                            letterSpacing: 0.6,
                            color: Theme.of(context).hintColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${controller.stepIndex + 1}/${controller.steps.length}',
                          style: robotoMedium.copyWith(
                            fontSize: Dimensions.fontSizeSmall,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: controller.isSaving
                        ? null
                        : () async {
                            final ok = await controller.submit();
                            if (!ok || !mounted) return;
                            if (controller.isFilled) {
                              await QuestionnaireSuccessDialog.showAndGoHome();
                            } else {
                              Get.back();
                            }
                          },
                    child: Text(trLabel('skip')),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 5,
                  backgroundColor: Theme.of(context).disabledColor.withValues(alpha: 0.25),
                  color: Theme.of(context).primaryColor,
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  Dimensions.paddingSizeDefault,
                  Dimensions.paddingSizeDefault,
                  Dimensions.paddingSizeDefault,
                  Dimensions.paddingSizeSmall,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.hint,
                      style: robotoMedium.copyWith(
                        fontSize: Dimensions.fontSizeSmall,
                        color: const Color(0xFFFF9900),
                      ),
                    ),
                    const SizedBox(height: Dimensions.paddingSizeSmall),
                    Text(
                      step.label,
                      style: robotoBold.copyWith(
                        fontSize: Dimensions.fontSizeLarge,
                        color: Theme.of(context).primaryColor,
                        height: 1.35,
                      ),
                    ),
                    if ((step.description ?? '').isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        step.description!,
                        style: robotoRegular.copyWith(
                          fontSize: Dimensions.fontSizeSmall,
                          color: Theme.of(context).hintColor,
                          height: 1.4,
                        ),
                      ),
                    ],
                    const SizedBox(height: Dimensions.paddingSizeDefault),
                    _buildInput(context, controller, step, selected),
                    if (step.allowCustomText &&
                        step.type != QuestionnaireInputType.textarea &&
                        (step.customTextKey ?? '').isNotEmpty) ...[
                      const SizedBox(height: Dimensions.paddingSizeDefault),
                      _CustomAnswerField(
                        key: ValueKey('custom_${step.customTextKey}'),
                        initialValue: controller.customText(step.customTextKey!),
                        hint: step.customTextHint ?? 'Type here…',
                        onChanged: (v) => controller.setCustomText(step.customTextKey!, v),
                      ),
                    ],
                    if (showOtherText && (step.otherKey ?? '').isNotEmpty) ...[
                      const SizedBox(height: Dimensions.paddingSizeDefault),
                      _CustomAnswerField(
                        key: ValueKey('other_${step.otherKey}'),
                        initialValue: controller.customText(step.otherKey!),
                        hint: 'Please specify…',
                        onChanged: (v) => controller.setCustomText(step.otherKey!, v),
                      ),
                    ],
                    if (showEmergencyText) ...[
                      const SizedBox(height: Dimensions.paddingSizeDefault),
                      Text(
                        (step.followupLabel ?? 'If Yes, under what conditions?').toUpperCase(),
                        style: robotoMedium.copyWith(
                          fontSize: Dimensions.fontSizeExtraSmall,
                          letterSpacing: 0.5,
                          color: Theme.of(context).hintColor,
                        ),
                      ),
                      const SizedBox(height: Dimensions.paddingSizeSmall),
                      _CustomAnswerField(
                        key: const ValueKey('emergency_conditions'),
                        initialValue: controller.customText('emergency_conditions'),
                        hint: 'Describe conditions…',
                        onChanged: (v) => controller.setCustomText('emergency_conditions', v),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  Dimensions.paddingSizeDefault,
                  Dimensions.paddingSizeSmall,
                  Dimensions.paddingSizeDefault,
                  Dimensions.paddingSizeDefault,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        btnTxt: trLabel('previous'),
                        transparent: true,
                        showBorder: true,
                        onPressed: controller.stepIndex > 0 && !controller.isSaving
                            ? controller.previousStep
                            : null,
                      ),
                    ),
                    const SizedBox(width: Dimensions.paddingSizeSmall),
                    Expanded(
                      flex: 2,
                      child: CustomButton(
                        btnTxt: trLabel('save_and_continue'),
                        isLoading: controller.isSaving,
                        onPressed: controller.canSaveAndContinue && !controller.isSaving
                            ? () async {
                                final done = await controller.saveAndContinue();
                                if (!mounted || !done) return;
                                await QuestionnaireSuccessDialog.showAndGoHome();
                              }
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildInput(
    BuildContext context,
    QuestionnaireController controller,
    QuestionnaireStep step,
    Set<String> selected,
  ) {
    if (step.type == QuestionnaireInputType.textarea) {
      return _CustomAnswerField(
        key: ValueKey('textarea_${step.customTextKey ?? step.id}'),
        initialValue: controller.customText(step.customTextKey ?? step.id),
        hint: step.customTextHint ?? 'Type here…',
        onChanged: (v) => controller.setCustomText(step.customTextKey ?? step.id, v),
      );
    }

    if (step.type == QuestionnaireInputType.moneyPair) {
      return _MoneyPairInputs(
        dailyValue: controller.customText('earning_daily'),
        monthlyValue: controller.customText('earning_monthly'),
        onDailyChanged: (v) => controller.setCustomText('earning_daily', v),
        onMonthlyChanged: (v) => controller.setCustomText('earning_monthly', v),
      );
    }

    final options = controller.optionsForStep(step);

    void onSelect(String value) {
      if (step.multi) {
        controller.toggleMulti(step.id, value);
        return;
      }
      controller.selectSingle(step.id, value);
      if (step.autoNext &&
          value != 'other' &&
          (step.followupWhen == null || value != step.followupWhen)) {
        Future.delayed(const Duration(milliseconds: 180), () async {
          if (!mounted) return;
          final done = await controller.saveAndContinue();
          if (!mounted || !done) return;
          await QuestionnaireSuccessDialog.showAndGoHome();
        });
      }
    }

    if (options.isEmpty && step.fromSubscriptions) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'No subscribed services found yet — type your skills below.',
            style: robotoRegular.copyWith(
              fontSize: Dimensions.fontSizeSmall,
              color: Theme.of(context).hintColor,
            ),
          ),
        ],
      );
    }

    if (step.type == QuestionnaireInputType.select) {
      return _SingleSelectInput(
        options: options,
        value: selected.isEmpty ? null : selected.first,
        hint: 'Search area…',
        onChanged: (v) {
          if (v == null || v.isEmpty) {
            controller.selectSingle(step.id, '');
            return;
          }
          onSelect(v);
        },
      );
    }

    if (step.type == QuestionnaireInputType.multiSelect) {
      return _MultiSelectInput(
        options: options,
        selected: selected,
        hint: step.id.contains('working_area') ? 'Search areas…' : 'Search…',
        onToggle: onSelect,
      );
    }

    if (step.type == QuestionnaireInputType.chips) {
      return _OptionChips(
        options: options,
        selected: selected,
        multi: step.multi,
        onTap: onSelect,
      );
    }

    return _OptionCards(
      options: options,
      selected: selected,
      multi: step.multi,
      onTap: onSelect,
    );
  }
}

class _MoneyPairInputs extends StatelessWidget {
  final String dailyValue;
  final String monthlyValue;
  final ValueChanged<String> onDailyChanged;
  final ValueChanged<String> onMonthlyChanged;

  const _MoneyPairInputs({
    required this.dailyValue,
    required this.monthlyValue,
    required this.onDailyChanged,
    required this.onMonthlyChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Daily',
          style: robotoMedium.copyWith(
            fontSize: Dimensions.fontSizeSmall,
            color: Theme.of(context).primaryColor,
          ),
        ),
        const SizedBox(height: 6),
        _CustomAnswerField(
          key: const ValueKey('earning_daily_text'),
          initialValue: dailyValue,
          hint: 'Type daily earning…',
          onChanged: onDailyChanged,
          minLines: 1,
          maxLines: 2,
        ),
        const SizedBox(height: 14),
        Text(
          'Monthly',
          style: robotoMedium.copyWith(
            fontSize: Dimensions.fontSizeSmall,
            color: Theme.of(context).primaryColor,
          ),
        ),
        const SizedBox(height: 6),
        _CustomAnswerField(
          key: const ValueKey('earning_monthly_text'),
          initialValue: monthlyValue,
          hint: 'Type monthly earning…',
          onChanged: onMonthlyChanged,
          minLines: 1,
          maxLines: 2,
        ),
      ],
    );
  }
}

class _SingleSelectInput extends StatefulWidget {
  final List<QuestionnaireOption> options;
  final String? value;
  final String hint;
  final ValueChanged<String?> onChanged;

  const _SingleSelectInput({
    required this.options,
    required this.value,
    required this.hint,
    required this.onChanged,
  });

  @override
  State<_SingleSelectInput> createState() => _SingleSelectInputState();
}

class _SingleSelectInputState extends State<_SingleSelectInput> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _labelFor(widget.value));
  }

  @override
  void didUpdateWidget(covariant _SingleSelectInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      final label = _labelFor(widget.value);
      if (_controller.text != label) {
        _controller.text = label;
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _labelFor(String? value) {
    if (value == null || value.isEmpty) return '';
    for (final o in widget.options) {
      if (o.value == value) return o.label;
    }
    return '';
  }

  List<QuestionnaireOption> _filter(String pattern) {
    final q = pattern.trim().toLowerCase();
    if (q.isEmpty) return widget.options.take(8).toList();
    return widget.options
        .where((o) => o.label.toLowerCase().contains(q) || o.value.toLowerCase().contains(q))
        .take(12)
        .toList();
  }

  InputDecoration _decoration(BuildContext context, {Widget? suffix}) {
    final primary = Theme.of(context).primaryColor;
    return InputDecoration(
      hintText: widget.hint,
      hintStyle: robotoRegular.copyWith(color: Colors.grey.shade500),
      prefixIcon: const Icon(Icons.search),
      suffixIcon: suffix,
      filled: true,
      fillColor: Theme.of(context).cardColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        borderSide: BorderSide(color: primary, width: 1.2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        borderSide: BorderSide(color: primary, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        borderSide: BorderSide(color: primary, width: 1.6),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;

    return TypeAheadField<QuestionnaireOption>(
      controller: _controller,
      suggestionsCallback: _filter,
      hideOnEmpty: false,
      constraints: const BoxConstraints(maxHeight: 280),
      builder: (context, controller, focusNode) {
        return TextField(
          controller: controller,
          focusNode: focusNode,
          style: robotoRegular.copyWith(
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
          decoration: _decoration(
            context,
            suffix: controller.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, size: 20),
                    onPressed: () {
                      controller.clear();
                      widget.onChanged(null);
                      setState(() {});
                    },
                  )
                : Icon(Icons.keyboard_arrow_down_rounded, color: primary),
          ),
          onChanged: (_) => setState(() {}),
        );
      },
      decorationBuilder: (context, child) {
        return Material(
          elevation: 6,
          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
          color: Theme.of(context).cardColor,
          child: child,
        );
      },
      itemBuilder: (context, option) {
        return ListTile(
          dense: true,
          leading: Icon(option.icon ?? Icons.location_on_outlined, color: primary, size: 20),
          title: Text(option.label, style: robotoMedium.copyWith(color: primary)),
        );
      },
      onSelected: (option) {
        _controller.text = option.label;
        widget.onChanged(option.value);
        setState(() {});
      },
      emptyBuilder: (_) => Padding(
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        child: Text(
          'No area found',
          style: robotoRegular.copyWith(color: Theme.of(context).hintColor),
        ),
      ),
    );
  }
}

class _MultiSelectInput extends StatefulWidget {
  final List<QuestionnaireOption> options;
  final Set<String> selected;
  final String hint;
  final ValueChanged<String> onToggle;

  const _MultiSelectInput({
    required this.options,
    required this.selected,
    required this.hint,
    required this.onToggle,
  });

  @override
  State<_MultiSelectInput> createState() => _MultiSelectInputState();
}

class _MultiSelectInputState extends State<_MultiSelectInput> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<QuestionnaireOption> _filter(String pattern) {
    final q = pattern.trim().toLowerCase();
    final available = widget.options
        .where((o) => !widget.selected.contains(o.value) || o.value == 'other')
        .toList();
    if (q.isEmpty) return available.take(8).toList();
    return available
        .where((o) => o.label.toLowerCase().contains(q) || o.value.toLowerCase().contains(q))
        .take(12)
        .toList();
  }

  List<QuestionnaireOption> get _selectedOptions => widget.options
      .where((o) => widget.selected.contains(o.value))
      .toList();

  InputDecoration _decoration(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    return InputDecoration(
      hintText: widget.hint,
      hintStyle: robotoRegular.copyWith(color: Colors.grey.shade500),
      prefixIcon: const Icon(Icons.search),
      suffixIcon: Icon(Icons.keyboard_arrow_down_rounded, color: primary),
      filled: true,
      fillColor: Theme.of(context).cardColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        borderSide: BorderSide(color: primary, width: 1.2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        borderSide: BorderSide(color: primary, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        borderSide: BorderSide(color: primary, width: 1.6),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final selectedOpts = _selectedOptions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TypeAheadField<QuestionnaireOption>(
          controller: _controller,
          suggestionsCallback: _filter,
          hideOnEmpty: false,
          constraints: const BoxConstraints(maxHeight: 280),
          builder: (context, controller, focusNode) {
            return TextField(
              controller: controller,
              focusNode: focusNode,
              style: robotoRegular.copyWith(
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
              decoration: _decoration(context),
            );
          },
          decorationBuilder: (context, child) {
            return Material(
              elevation: 6,
              borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
              color: Theme.of(context).cardColor,
              child: child,
            );
          },
          itemBuilder: (context, option) {
            final already = widget.selected.contains(option.value);
            return ListTile(
              dense: true,
              leading: Icon(option.icon ?? Icons.location_on_outlined, color: primary, size: 20),
              title: Text(option.label, style: robotoMedium.copyWith(color: primary)),
              trailing: already ? Icon(Icons.check, color: primary, size: 18) : null,
            );
          },
          onSelected: (option) {
            if (!widget.selected.contains(option.value) || option.value == 'other') {
              widget.onToggle(option.value);
            }
            _controller.clear();
            setState(() {});
          },
          emptyBuilder: (_) => Padding(
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            child: Text(
              'No area found',
              style: robotoRegular.copyWith(color: Theme.of(context).hintColor),
            ),
          ),
        ),
        if (selectedOpts.isNotEmpty) ...[
          const SizedBox(height: Dimensions.paddingSizeSmall),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: selectedOpts.map((o) {
              return InputChip(
                label: Text(o.label),
                deleteIcon: const Icon(Icons.close, size: 16),
                onDeleted: () {
                  widget.onToggle(o.value);
                  setState(() {});
                },
                backgroundColor: primary.withValues(alpha: 0.08),
                side: BorderSide(color: primary.withValues(alpha: 0.35)),
                labelStyle: robotoMedium.copyWith(
                  fontSize: Dimensions.fontSizeSmall,
                  color: primary,
                ),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }
}

class _CustomAnswerField extends StatefulWidget {
  final String initialValue;
  final String hint;
  final ValueChanged<String> onChanged;
  final int minLines;
  final int maxLines;

  const _CustomAnswerField({
    super.key,
    required this.initialValue,
    required this.hint,
    required this.onChanged,
    this.minLines = 2,
    this.maxLines = 3,
  });

  @override
  State<_CustomAnswerField> createState() => _CustomAnswerFieldState();
}

class _CustomAnswerFieldState extends State<_CustomAnswerField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    return TextField(
      controller: _controller,
      onChanged: widget.onChanged,
      minLines: widget.minLines,
      maxLines: widget.maxLines,
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
      style: robotoRegular.copyWith(
        fontSize: Dimensions.fontSizeDefault,
        color: Theme.of(context).textTheme.bodyLarge?.color,
      ),
      decoration: InputDecoration(
        hintText: widget.hint,
        hintStyle: robotoRegular.copyWith(
          fontSize: Dimensions.fontSizeDefault,
          color: Colors.grey.shade500,
        ),
        filled: true,
        fillColor: Theme.of(context).cardColor,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
          borderSide: BorderSide(color: primary.withValues(alpha: 0.35)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
          borderSide: BorderSide(color: primary.withValues(alpha: 0.35)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
      ),
    );
  }
}

class _OptionChips extends StatelessWidget {
  final List<QuestionnaireOption> options;
  final Set<String> selected;
  final bool multi;
  final ValueChanged<String> onTap;

  const _OptionChips({
    required this.options,
    required this.selected,
    required this.multi,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _OptionList(
      options: options,
      selected: selected,
      multi: multi,
      onTap: onTap,
    );
  }
}

class _OptionCards extends StatelessWidget {
  final List<QuestionnaireOption> options;
  final Set<String> selected;
  final bool multi;
  final ValueChanged<String> onTap;

  const _OptionCards({
    required this.options,
    required this.selected,
    required this.multi,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _OptionList(
      options: options,
      selected: selected,
      multi: multi,
      onTap: onTap,
    );
  }
}

/// One option per row (full width), same rhythm as question blocks.
class _OptionList extends StatelessWidget {
  final List<QuestionnaireOption> options;
  final Set<String> selected;
  final bool multi;
  final ValueChanged<String> onTap;

  const _OptionList({
    required this.options,
    required this.selected,
    required this.multi,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;

    return Column(
      children: [
        for (var i = 0; i < options.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          Builder(
            builder: (context) {
              final o = options[i];
              final on = selected.contains(o.value);
              return Material(
                color: on ? primary.withValues(alpha: 0.08) : Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                child: InkWell(
                  borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                  onTap: () => onTap(o.value),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                      border: Border.all(color: primary, width: on ? 1.6 : 1.2),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          o.icon ?? Icons.circle_outlined,
                          size: 22,
                          color: primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                o.label,
                                style: robotoMedium.copyWith(
                                  fontSize: Dimensions.fontSizeDefault,
                                  color: primary,
                                  height: 1.3,
                                ),
                              ),
                              if ((o.sub ?? '').isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  o.sub!,
                                  style: robotoRegular.copyWith(
                                    fontSize: Dimensions.fontSizeSmall,
                                    color: primary.withValues(alpha: 0.7),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          on
                              ? (multi ? Icons.check_box_rounded : Icons.check_circle_rounded)
                              : (multi ? Icons.check_box_outline_blank_rounded : Icons.circle_outlined),
                          size: 22,
                          color: primary,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}
