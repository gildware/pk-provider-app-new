import 'package:get/get.dart';
import 'package:panun_kaergar_provider/util/core_export.dart';

class QuestionnaireController extends GetxController implements GetxService {
  final QuestionnaireRepo questionnaireRepo;

  QuestionnaireController({required this.questionnaireRepo});

  bool _loading = false;
  bool get isLoading => _loading;

  bool _saving = false;
  bool get isSaving => _saving;

  bool _isFilled = false;
  bool get isFilled => _isFilled;

  bool _promptDismissed = false;
  bool get promptDismissed => _promptDismissed;

  bool _flowReady = false;
  bool get flowReady => _flowReady;

  int _answeredCount = 0;
  int get answeredCount => _answeredCount;

  int _questionCount = 0;
  int get questionCount => _questionCount;

  Map<String, dynamic> _answers = {};
  Map<String, dynamic> get answers => _answers;

  Map<String, dynamic> _appUi = {};
  Map<String, dynamic> get appUi => _appUi;

  int _stepIndex = 0;
  int get stepIndex => _stepIndex;

  List<QuestionnaireStep> _steps = [];
  List<QuestionnaireStep> get steps => _steps;

  List<QuestionnaireOption> _subcategoryOptions = [];
  List<QuestionnaireOption> _areaOptions = [];

  /// Keep showing the dashboard card until every question is answered.
  bool get showDashboardPrompt {
    if (_steps.isNotEmpty) {
      return _countAnsweredSteps() < _steps.length;
    }
    if (_questionCount > 0) {
      return _answeredCount < _questionCount;
    }
    return !_isFilled;
  }

  @override
  void onInit() {
    super.onInit();
    _promptDismissed = questionnaireRepo.isPromptDismissed();
  }

  Future<void> loadStatus({bool reload = false, bool manageLoading = true}) async {
    if (_loading && !reload) return;
    if (manageLoading) {
      _loading = true;
      update();
    }

    try {
      final response = await questionnaireRepo.getQuestionnaire();
      if (response.statusCode == 200 && response.body is Map) {
        final content = response.body['content'];
        final status = QuestionnaireStatus.fromJson(
          content is Map ? Map<String, dynamic>.from(content) : null,
        );
        _answeredCount = status.answeredCount;
        _questionCount = status.questionCount;
        _isFilled = status.isFilled ||
            (_questionCount > 0 && _answeredCount >= _questionCount);
        _answers = Map<String, dynamic>.from(status.answers);
        _appUi = Map<String, dynamic>.from(status.appUi);
        if (status.areaOptions.isNotEmpty) {
          _areaOptions = List<QuestionnaireOption>.from(status.areaOptions);
        }
        if (_isFilled) {
          await questionnaireRepo.clearPromptDismissed();
          _promptDismissed = false;
        }
      }
    } catch (_) {}

    if (manageLoading) {
      _loading = false;
      update();
    }
  }

  void applyOverviewStatus({
    required bool isFilled,
    int answeredCount = 0,
    int questionCount = 0,
  }) {
    _answeredCount = answeredCount;
    if (questionCount > 0) {
      _questionCount = questionCount;
    }
    _isFilled = isFilled ||
        (_questionCount > 0 && _answeredCount >= _questionCount);
    if (_isFilled) {
      _promptDismissed = false;
      questionnaireRepo.clearPromptDismissed();
    }
    update();
  }

  Future<void> dismissPrompt() async {
    await questionnaireRepo.dismissPrompt();
    _promptDismissed = true;
    update();
  }

  Future<void> prepareFlow() async {
    _loading = true;
    _flowReady = false;
    _stepIndex = 0;
    _steps = [];
    // Do not call update() synchronously here — initState/build may still be
    // running, and GetBuilder.update() during build aborts this method before
    // flowReady can be set (leaving the screen stuck on the loader).

    try {
      await Future.wait([
        loadStatus(reload: true, manageLoading: false),
        _loadSubscriptionOptions(),
      ]).timeout(const Duration(seconds: 12));
    } catch (_) {
      // Still open the form with whatever data we have.
    }

    try {
      _steps = _buildSteps();
      _hydrateSelectionsFromSaved();
      _stepIndex = firstUnansweredIndex();
      _answeredCount = _countAnsweredSteps();
      if (_steps.isNotEmpty) {
        _questionCount = _steps.length;
      }
      _isFilled = _steps.isNotEmpty && _answeredCount >= _steps.length;
    } catch (_) {
      if (_steps.isEmpty) {
        try {
          _steps = _buildSteps();
        } catch (_) {}
      }
    } finally {
      _flowReady = true;
      _loading = false;
      update();
    }
  }

  bool isStepAnswered(QuestionnaireStep step) {
    if (step.type == QuestionnaireInputType.moneyPair) {
      return customText('earning_daily').trim().isNotEmpty ||
          customText('earning_monthly').trim().isNotEmpty;
    }
    if (step.type == QuestionnaireInputType.textarea) {
      return customText(step.customTextKey ?? step.id).trim().isNotEmpty;
    }
    if (step.id == 'expertise') {
      return selectedValues(step.id).isNotEmpty ||
          customText('expertise_custom').trim().isNotEmpty;
    }

    final selected = selectedValues(step.id).map((e) => e.toString()).toList();
    if (selected.isEmpty) return false;

    if (isOtherSelected(step) && (step.otherKey ?? '').isNotEmpty) {
      return customText(step.otherKey!).trim().isNotEmpty;
    }

    if (step.id == 'emergency_off_day' && selected.contains('yes')) {
      return customText('emergency_conditions').trim().isNotEmpty;
    }

    return true;
  }

  int _countAnsweredSteps() {
    var count = 0;
    for (final step in _steps) {
      if (isStepAnswered(step)) count++;
    }
    return count;
  }

  int firstUnansweredIndex() {
    for (var i = 0; i < _steps.length; i++) {
      if (!isStepAnswered(_steps[i])) return i;
    }
    // All answered — open from the first question for review/edit.
    return 0;
  }

  /// Next unanswered step after [fromIndex], or `-1` if none remain.
  int nextUnansweredIndex({int? fromIndex}) {
    final start = (fromIndex ?? _stepIndex) + 1;
    for (var i = start; i < _steps.length; i++) {
      if (!isStepAnswered(_steps[i])) return i;
    }
    return -1;
  }


  Future<void> _loadSubscriptionOptions() async {
    _subcategoryOptions = [];
    try {
      if (!Get.isRegistered<SubcategorySubscriptionController>()) return;
      final sub = Get.find<SubcategorySubscriptionController>();

      // Reuse cached list when possible; never block the form on this fetch.
      if (sub.subscriptionList.isEmpty) {
        await sub
            .getMySubscriptionData(1, false)
            .timeout(const Duration(seconds: 8));
      }

      final seen = <String>{};
      for (final item in sub.subscriptionList) {
        final catId = item.categoryId?.toString() ?? '';
        final catName = (item.categoryName ?? '').trim();
        final subId = item.subCategoryId?.toString() ?? item.subCategory?.id?.toString() ?? '';
        final subName = (item.subCategory?.name ?? '').trim();
        if (subId.isEmpty || subName.isEmpty || seen.contains(subId)) continue;
        seen.add(subId);
        _subcategoryOptions.add(QuestionnaireOption(
          value: subId,
          label: subName,
          sub: catName.isNotEmpty ? catName : null,
          categoryId: catId.isNotEmpty ? catId : null,
          icon: Icons.handyman_outlined,
        ));
      }
    } catch (_) {}
  }

  /// Mirrors admin Onboarding Questionnaire — option values match backend schema.
  List<QuestionnaireStep> _buildSteps() {
    return [
      QuestionnaireStep(
        id: 'expertise',
        section: 'Expertise & Availability',
        label: 'What is your main area of expertise, and what other related services or types of work can you also provide?',
        hint: 'Select all skills that apply',
        description:
            'Pick from your subscribed services. First selected becomes Main Expertise; the rest are Other Services. You can also type extra skills below.',
        type: QuestionnaireInputType.chips,
        multi: true,
        fromSubscriptions: true,
        options: _subcategoryOptions,
        allowCustomText: true,
        customTextKey: 'expertise_custom',
        customTextHint: 'Type any other skills or services…',
      ),
      QuestionnaireStep(
        id: 'main_working_area',
        section: 'Expertise & Availability',
        label: 'What is your main working area?',
        hint: 'Select one or more',
        description: 'Primary areas where you usually work.',
        type: QuestionnaireInputType.multiSelect,
        multi: true,
        otherKey: 'main_working_area_other',
        options: _areaChoiceOptions(),
      ),
      QuestionnaireStep(
        id: 'other_working_areas',
        section: 'Expertise & Availability',
        label: 'What other areas can you cover?',
        hint: 'Select one or more',
        description: 'Additional areas you can travel to for jobs.',
        type: QuestionnaireInputType.multiSelect,
        multi: true,
        otherKey: 'other_working_areas_other',
        options: _otherAreaChoiceOptions(),
      ),
      const QuestionnaireStep(
        id: 'days_available',
        section: 'Expertise & Availability',
        label: 'How many days a week are you normally available for work?',
        hint: 'Tap one',
        description: 'Your normal weekly availability for scheduled jobs.',
        type: QuestionnaireInputType.cards,
        autoNext: false,
        otherKey: 'days_available_other',
        options: [
          QuestionnaireOption(value: '5_days', label: '5 Days', icon: Icons.event_available_outlined),
          QuestionnaireOption(value: '6_days', label: '6 days', icon: Icons.date_range_outlined),
          QuestionnaireOption(value: '7_days', label: '7 Days', icon: Icons.calendar_month_outlined),
          QuestionnaireOption(value: 'flexible', label: 'Flexible', icon: Icons.swap_horiz_rounded),
          QuestionnaireOption(value: 'other', label: 'Other', icon: Icons.edit_outlined, isOther: true),
        ],
      ),
      const QuestionnaireStep(
        id: 'max_travel',
        section: 'Expertise & Availability',
        label: 'What is the maximum total distance you are willing to travel to provide a service?',
        hint: 'Tap one',
        description: 'Maximum travel distance from your base for a job.',
        type: QuestionnaireInputType.cards,
        otherKey: 'max_travel_other',
        options: [
          QuestionnaireOption(value: '1_4_kms', label: '1-4 Kms', sub: 'Nearby only', icon: Icons.location_on_outlined),
          QuestionnaireOption(value: '5_10_kms', label: '5-10 Kms', sub: 'Same city', icon: Icons.directions_bike_outlined),
          QuestionnaireOption(value: '10_15_kms', label: '10-15 Kms', sub: 'Wider cover', icon: Icons.directions_car_outlined),
          QuestionnaireOption(value: 'any', label: 'Any distance', sub: 'Flexible', icon: Icons.map_outlined),
          QuestionnaireOption(value: 'other', label: 'Other', icon: Icons.edit_outlined, isOther: true),
        ],
      ),
      const QuestionnaireStep(
        id: 'working_hours',
        section: 'Expertise & Availability',
        label: 'What are your usual working hours during the day?',
        hint: 'Tap a preset',
        description: 'Saved as your usual from–to working hours.',
        type: QuestionnaireInputType.cards,
        options: [
          QuestionnaireOption(value: '9_5', label: '9:00 AM – 5:00 PM', icon: Icons.schedule_outlined),
          QuestionnaireOption(value: '10_6', label: '10:00 AM – 6:00 PM', icon: Icons.access_time_outlined),
          QuestionnaireOption(value: '8_4', label: '8:00 AM – 4:00 PM', icon: Icons.wb_sunny_outlined),
          QuestionnaireOption(value: 'flexible', label: 'Flexible', icon: Icons.all_inclusive_outlined),
        ],
      ),
      const QuestionnaireStep(
        id: 'emergency_off_day',
        section: 'Expertise & Availability',
        label: 'If you receive an emergency service request on your off day, are you willing to take the job?',
        hint: 'Tap one',
        description: 'If Yes, describe the conditions in the box below.',
        type: QuestionnaireInputType.cards,
        options: [
          QuestionnaireOption(value: 'yes', label: 'Yes', icon: Icons.check_circle_outline),
          QuestionnaireOption(value: 'no', label: 'No', icon: Icons.cancel_outlined),
        ],
        followupWhen: 'yes',
        followupId: 'emergency_conditions',
        followupLabel: 'If Yes, under what conditions?',
        allowCustomText: false,
      ),
      const QuestionnaireStep(
        id: 'years_experience',
        section: 'Expertise & Availability',
        label: 'How many Years of Experience do you have?',
        hint: 'Tap one',
        description: 'Total hands-on years in your trade.',
        type: QuestionnaireInputType.cards,
        autoNext: true,
        options: [
          QuestionnaireOption(value: '0_1', label: '0-1 Years', icon: Icons.spa_outlined),
          QuestionnaireOption(value: '2_4', label: '2-4 years', icon: Icons.trending_up_outlined),
          QuestionnaireOption(value: '5_7', label: '5-7 years', icon: Icons.workspace_premium_outlined),
          QuestionnaireOption(value: '10_plus', label: '10+ years', icon: Icons.military_tech_outlined),
        ],
      ),
      const QuestionnaireStep(
        id: 'job_types',
        section: 'Jobs, Earnings & Expectations',
        label: 'What type of jobs do you prefer to take? (Select all that apply)',
        hint: 'Select all that apply',
        description: 'Choose the job sizes you prefer.',
        type: QuestionnaireInputType.cards,
        multi: true,
        options: [
          QuestionnaireOption(value: 'small', label: 'Small Jobs', sub: 'Up to half a day', icon: Icons.bolt_outlined),
          QuestionnaireOption(value: 'medium', label: 'Medium Jobs', sub: '1-2 days', icon: Icons.view_day_outlined),
          QuestionnaireOption(value: 'large', label: 'Large Jobs', sub: '3-4 days', icon: Icons.apartment_outlined),
          QuestionnaireOption(value: 'long_term', label: 'Long-Term Projects', sub: '1 week or more', icon: Icons.calendar_view_month_outlined),
        ],
      ),
      const QuestionnaireStep(
        id: 'travel_mode',
        section: 'Jobs, Earnings & Expectations',
        label: 'How do you normally travel to customers?',
        hint: 'Tap one',
        description: 'Your usual way of reaching the job site.',
        type: QuestionnaireInputType.cards,
        otherKey: 'travel_mode_other',
        options: [
          QuestionnaireOption(value: 'by_foot', label: 'By Foot', icon: Icons.directions_walk_outlined),
          QuestionnaireOption(value: 'bike_scooter', label: 'Bike/scooter', icon: Icons.two_wheeler_outlined),
          QuestionnaireOption(value: 'public_transport', label: 'Public Transport', icon: Icons.directions_bus_outlined),
          QuestionnaireOption(value: 'car', label: 'Car / van', icon: Icons.directions_car_filled_outlined),
          QuestionnaireOption(value: 'other', label: 'Other', icon: Icons.edit_outlined, isOther: true),
        ],
      ),
      const QuestionnaireStep(
        id: 'current_earnings',
        section: 'Jobs, Earnings & Expectations',
        label: 'What is your average current earning from your work?',
        hint: 'Type your answer',
        description: 'Enter average daily and monthly earnings as text. No options — type freely.',
        type: QuestionnaireInputType.moneyPair,
        options: [],
      ),
      const QuestionnaireStep(
        id: 'min_job_value',
        section: 'Jobs, Earnings & Expectations',
        label: 'What is the minimum job value you are willing to accept?',
        hint: 'Tap one',
        description: 'Smallest job value you will take.',
        type: QuestionnaireInputType.cards,
        otherKey: 'min_job_value_other',
        options: [
          QuestionnaireOption(value: '200_300', label: '₹ 200-300', icon: Icons.payments_outlined),
          QuestionnaireOption(value: '400_500', label: '₹ 400-500', icon: Icons.account_balance_wallet_outlined),
          QuestionnaireOption(value: 'daily_basis', label: 'Daily Basis', icon: Icons.today_outlined),
          QuestionnaireOption(value: 'negotiable', label: 'Negotiable', icon: Icons.handshake_outlined),
          QuestionnaireOption(value: 'other', label: 'Other', icon: Icons.edit_outlined, isOther: true),
        ],
      ),
      const QuestionnaireStep(
        id: 'problems',
        section: 'Jobs, Earnings & Expectations',
        label: 'What problems do you currently face as a service provider?',
        hint: 'Select all that apply',
        description: 'Helps us improve matching and support.',
        type: QuestionnaireInputType.chips,
        multi: true,
        otherKey: 'problems_other',
        options: [
          QuestionnaireOption(
            value: 'finding_customers',
            label: 'Finding customers',
            sub: 'Hard to get consistent new leads for my services',
            icon: Icons.person_search_outlined,
          ),
          QuestionnaireOption(
            value: 'no_regular_work',
            label: 'Irregular work',
            sub: 'Jobs come in bursts with long quiet periods in between',
            icon: Icons.work_off_outlined,
          ),
          QuestionnaireOption(
            value: 'payment_delays',
            label: 'Payment delays',
            sub: 'Customers or platforms take too long to pay after the job',
            icon: Icons.hourglass_bottom_outlined,
          ),
          QuestionnaireOption(
            value: 'low_rates',
            label: 'Low rates',
            sub: 'Clients push prices below what the work is worth',
            icon: Icons.trending_down_outlined,
          ),
          QuestionnaireOption(
            value: 'travel_cost',
            label: 'Travel cost',
            sub: 'Fuel and travel eat into already thin margins',
            icon: Icons.local_gas_station_outlined,
          ),
          QuestionnaireOption(
            value: 'other',
            label: 'Other',
            sub: 'A problem not listed above',
            icon: Icons.edit_outlined,
            isOther: true,
          ),
        ],
      ),
      const QuestionnaireStep(
        id: 'expectations',
        section: 'Jobs, Earnings & Expectations',
        label: 'What do you expect from Panun Kaergar as a service provider?',
        hint: 'Select all that apply',
        description: 'What matters most for you on the platform.',
        type: QuestionnaireInputType.chips,
        multi: true,
        otherKey: 'expectations_other',
        options: [
          QuestionnaireOption(
            value: 'complaint_support',
            label: 'Complaint support',
            sub: 'Help handling customer complaints, disputes, and issues',
            icon: Icons.support_agent_outlined,
          ),
          QuestionnaireOption(
            value: 'regular_work',
            label: 'Regular work',
            sub: 'Steady job flow so I can plan my week with confidence',
            icon: Icons.work_outline,
          ),
          QuestionnaireOption(
            value: 'timely_payment',
            label: 'Timely payment',
            sub: 'Get paid on time after completing jobs',
            icon: Icons.paid_outlined,
          ),
          QuestionnaireOption(
            value: 'more_customers',
            label: 'More customers',
            sub: 'Reach more people who need my services',
            icon: Icons.groups_outlined,
          ),
          QuestionnaireOption(
            value: 'fair_rates',
            label: 'Fair rates',
            sub: 'Transparent pricing that values my skill and time',
            icon: Icons.balance_outlined,
          ),
          QuestionnaireOption(
            value: 'other',
            label: 'Other',
            sub: 'An expectation not listed above',
            icon: Icons.edit_outlined,
            isOther: true,
          ),
        ],
      ),
    ];
  }

  List<QuestionnaireOption> _areaChoiceOptions() {
    return [
      ..._areaOptions,
      const QuestionnaireOption(
        value: 'other',
        label: 'Other',
        icon: Icons.edit_outlined,
        isOther: true,
      ),
    ];
  }

  List<QuestionnaireOption> _otherAreaChoiceOptions() {
    final mainIds = selectedValues('main_working_area')
        .map((e) => e.toString())
        .where((v) => v.isNotEmpty && v != 'other')
        .toSet();
    final base = mainIds.isEmpty
        ? _areaOptions
        : _areaOptions.where((o) => !mainIds.contains(o.value)).toList();
    return [
      ...base,
      const QuestionnaireOption(
        value: 'other',
        label: 'Other',
        icon: Icons.edit_outlined,
        isOther: true,
      ),
    ];
  }

  void _hydrateSelectionsFromSaved() {
    for (final step in _steps) {
      if (_appUi.containsKey(step.id)) continue;
      if (_answers.containsKey(step.id)) {
        _appUi[step.id] = _answers[step.id];
      }
    }
    // Text fields
    for (final key in [
      'main_working_area_other',
      'other_working_areas_other',
      'days_available_other',
      'max_travel_other',
      'travel_mode_other',
      'min_job_value_other',
      'problems_other',
      'expectations_other',
      'emergency_conditions',
      'expertise_custom',
      'earning_daily',
      'earning_monthly',
    ]) {
      if (!_appUi.containsKey(key) && _answers[key] != null) {
        _appUi[key] = _answers[key];
      }
    }
  }

  List selectedValues(String id) {
    final v = _appUi[id];
    if (v is List) return List.from(v);
    if (v == null || v.toString().isEmpty) return [];
    return [v];
  }

  String customText(String key) => (_appUi[key] ?? '').toString();

  void setCustomText(String key, String value) {
    _appUi[key] = value;
    update();
  }

  bool get canSaveAndContinue {
    if (_steps.isEmpty || _stepIndex < 0 || _stepIndex >= _steps.length) {
      return false;
    }
    return isStepAnswered(_steps[_stepIndex]);
  }

  List<QuestionnaireOption> optionsForStep(QuestionnaireStep step) {
    if (step.id == 'expertise') return _subcategoryOptions;
    if (step.id == 'main_working_area') return _areaChoiceOptions();
    if (step.id == 'other_working_areas') return _otherAreaChoiceOptions();
    return step.options;
  }

  void selectSingle(String id, String value) {
    if (value.isEmpty) {
      _appUi.remove(id);
    } else {
      _appUi[id] = value;
    }
    update();
  }

  void toggleMulti(String id, String value) {
    final cur = selectedValues(id).map((e) => e.toString()).toSet();
    if (cur.contains(value)) {
      cur.remove(value);
    } else {
      cur.add(value);
    }
    _appUi[id] = cur.toList();
    if (id == 'main_working_area') {
      final others = selectedValues('other_working_areas').map((e) => e.toString()).toList();
      others.removeWhere(cur.contains);
      _appUi['other_working_areas'] = others;
      _steps = _buildSteps();
      final idx = _steps.indexWhere((s) => s.id == id);
      if (idx >= 0) _stepIndex = idx;
    }
    update();
  }

  void setMultiSelection(String id, List<String> values) {
    _appUi[id] = values;
    update();
  }

  void goToStep(int index) {
    if (index < 0 || index >= _steps.length) return;
    _stepIndex = index;
    update();
  }

  void nextStep() {
    if (_stepIndex >= _steps.length - 1) return;
    _stepIndex += 1;
    update();
  }

  void previousStep() {
    if (_stepIndex <= 0) return;
    _stepIndex -= 1;
    update();
  }

  bool isOtherSelected(QuestionnaireStep step) {
    if (step.otherKey == null) return false;
    return selectedValues(step.id).map((e) => e.toString()).contains('other');
  }

  /// Builds payload with backend answer keys/values only.
  Map<String, dynamic> _buildAnswersPayload() {
    final payload = <String, dynamic>{};

    // expertise → text_pair main_expertise + other_services
    final skillIds = selectedValues('expertise').map((e) => e.toString()).toList();
    final skillNames = _subcategoryOptions
        .where((o) => skillIds.contains(o.value))
        .map((o) => o.label)
        .toList();
    final expertiseCustom = customText('expertise_custom').trim();
    if (skillNames.isNotEmpty) {
      payload['main_expertise'] = skillNames.first;
      final others = skillNames.skip(1).toList();
      if (expertiseCustom.isNotEmpty) others.add(expertiseCustom);
      if (others.isNotEmpty) payload['other_services'] = others.join(', ');
    } else if (expertiseCustom.isNotEmpty) {
      payload['main_expertise'] = expertiseCustom;
    }

    void copyRadio(String key, {String? otherKey}) {
      final list = selectedValues(key).map((e) => e.toString()).toList();
      if (list.isEmpty) return;
      payload[key] = list.first;
      if (otherKey != null && list.first == 'other') {
        final other = customText(otherKey).trim();
        if (other.isNotEmpty) payload[otherKey] = other;
      }
    }

    void copyCheckbox(String key, {String? otherKey}) {
      final v = selectedValues(key).map((e) => e.toString()).toList();
      if (v.isEmpty) return;
      payload[key] = v;
      if (otherKey != null && v.contains('other')) {
        final other = customText(otherKey).trim();
        if (other.isNotEmpty) payload[otherKey] = other;
      }
    }

    copyCheckbox('main_working_area', otherKey: 'main_working_area_other');
    copyCheckbox('other_working_areas', otherKey: 'other_working_areas_other');
    copyRadio('days_available', otherKey: 'days_available_other');
    copyRadio('max_travel', otherKey: 'max_travel_other');
    copyRadio('emergency_off_day');
    copyRadio('years_experience');
    copyCheckbox('job_types');
    copyRadio('travel_mode', otherKey: 'travel_mode_other');
    copyRadio('min_job_value', otherKey: 'min_job_value_other');
    copyCheckbox('problems', otherKey: 'problems_other');
    copyCheckbox('expectations', otherKey: 'expectations_other');

    // working_hours → time_range keys
    final hoursList = selectedValues('working_hours').map((e) => e.toString()).toList();
    final hours = hoursList.isEmpty ? null : hoursList.first;
    if (hours != null) {
      switch (hours) {
        case '9_5':
          payload.addAll({
            'working_hours_from': '9:00',
            'working_hours_from_period': 'AM',
            'working_hours_to': '5:00',
            'working_hours_to_period': 'PM',
          });
          break;
        case '10_6':
          payload.addAll({
            'working_hours_from': '10:00',
            'working_hours_from_period': 'AM',
            'working_hours_to': '6:00',
            'working_hours_to_period': 'PM',
          });
          break;
        case '8_4':
          payload.addAll({
            'working_hours_from': '8:00',
            'working_hours_from_period': 'AM',
            'working_hours_to': '4:00',
            'working_hours_to_period': 'PM',
          });
          break;
        case 'flexible':
          payload.addAll({
            'working_hours_from': 'Flexible',
            'working_hours_from_period': 'AM',
            'working_hours_to': 'Flexible',
            'working_hours_to_period': 'PM',
          });
          break;
      }
    }

    // current_earnings → money_pair inputs
    final earningDaily = customText('earning_daily').trim();
    final earningMonthly = customText('earning_monthly').trim();
    if (earningDaily.isNotEmpty) payload['earning_daily'] = earningDaily;
    if (earningMonthly.isNotEmpty) payload['earning_monthly'] = earningMonthly;

    // emergency followup textarea
    if (selectedValues('emergency_off_day').map((e) => e.toString()).contains('yes')) {
      final conditions = customText('emergency_conditions').trim();
      if (conditions.isNotEmpty) payload['emergency_conditions'] = conditions;
    }

    return payload;
  }

  Future<bool> submit({bool refreshProfile = true}) async {
    if (_saving) return false;
    _saving = true;
    update();

    final payload = _buildAnswersPayload();
    bool ok = false;
    try {
      final response = await questionnaireRepo.saveQuestionnaire(
        answers: payload,
        appUi: Map<String, dynamic>.from(_appUi),
      );
      if (response.statusCode == 200) {
        final content = response.body is Map ? response.body['content'] : null;
        final status = QuestionnaireStatus.fromJson(
          content is Map ? Map<String, dynamic>.from(content) : null,
        );
        if (status.questionCount > 0) {
          _questionCount = status.questionCount;
        }
        final localAnswered = _steps.isNotEmpty ? _countAnsweredSteps() : 0;
        _answeredCount = localAnswered > 0
            ? localAnswered
            : status.answeredCount;
        _isFilled = status.isFilled ||
            (_steps.isNotEmpty && _answeredCount >= _steps.length) ||
            (_questionCount > 0 && _answeredCount >= _questionCount);
        _answers = Map<String, dynamic>.from(status.answers);
        _appUi = Map<String, dynamic>.from(
          status.appUi.isNotEmpty ? status.appUi : _appUi,
        );
        if (_isFilled) {
          await questionnaireRepo.clearPromptDismissed();
          _promptDismissed = false;
        }

        if (refreshProfile && Get.isRegistered<UserProfileController>()) {
          Get.find<UserProfileController>().getProviderInfo(reload: true);
        }
        ok = true;
      } else {
        showCustomSnackBar(
          response.body?['message']?.toString() ?? 'something_went_wrong'.tr,
          type: ToasterMessageType.error,
        );
      }
    } catch (_) {
      showCustomSnackBar('something_went_wrong'.tr, type: ToasterMessageType.error);
    }

    _saving = false;
    update();
    return ok;
  }

  /// Saves current answers, then advances to the next unanswered step.
  /// Returns `true` when the flow is complete (caller should close the screen).
  Future<bool> saveAndContinue() async {
    final ok = await submit(refreshProfile: false);
    if (!ok) return false;

    _answeredCount = _countAnsweredSteps();

    // Stay on this step until it has an answer.
    if (_stepIndex < _steps.length && !isStepAnswered(_steps[_stepIndex])) {
      update();
      return false;
    }

    final next = nextUnansweredIndex(fromIndex: _stepIndex);
    if (next < 0) {
      _isFilled = _steps.isNotEmpty && _answeredCount >= _steps.length;
      if (_isFilled) {
        await questionnaireRepo.clearPromptDismissed();
        _promptDismissed = false;
      }
      if (Get.isRegistered<UserProfileController>()) {
        Get.find<UserProfileController>().getProviderInfo(reload: true);
      }
      update();
      return true;
    }

    _stepIndex = next;
    update();
    return false;
  }
}
