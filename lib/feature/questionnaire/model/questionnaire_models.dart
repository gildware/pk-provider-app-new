import 'package:flutter/material.dart';

class QuestionnaireStatus {
  final bool isFilled;
  final int answeredCount;
  final int questionCount;
  final Map<String, dynamic> answers;
  final Map<String, dynamic> appUi;
  final List<QuestionnaireOption> areaOptions;

  const QuestionnaireStatus({
    this.isFilled = false,
    this.answeredCount = 0,
    this.questionCount = 0,
    this.answers = const {},
    this.appUi = const {},
    this.areaOptions = const [],
  });

  factory QuestionnaireStatus.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const QuestionnaireStatus();
    final answers = json['answers'] is Map
        ? Map<String, dynamic>.from(json['answers'] as Map)
        : <String, dynamic>{};
    final appUi = json['app_ui'] is Map
        ? Map<String, dynamic>.from(json['app_ui'] as Map)
        : (answers['app_ui'] is Map
            ? Map<String, dynamic>.from(answers['app_ui'] as Map)
            : <String, dynamic>{});
    final areaOptions = <QuestionnaireOption>[];
    final rawAreas = json['area_options'];
    if (rawAreas is List) {
      for (final item in rawAreas) {
        if (item is! Map) continue;
        final value = item['value']?.toString() ?? '';
        final label = item['label']?.toString() ?? '';
        if (value.isEmpty || label.isEmpty) continue;
        areaOptions.add(QuestionnaireOption(
          value: value,
          label: label,
          icon: Icons.location_on_outlined,
        ));
      }
    }
    return QuestionnaireStatus(
      isFilled: json['is_filled'] == true || json['is_filled'] == 1,
      answeredCount: int.tryParse('${json['answered_count'] ?? 0}') ?? 0,
      questionCount: int.tryParse('${json['question_count'] ?? 0}') ?? 0,
      answers: answers,
      appUi: appUi,
      areaOptions: areaOptions,
    );
  }
}

class QuestionnaireOption {
  final String value;
  final String label;
  final String? sub;
  final IconData? icon;
  final String? categoryId;
  final bool isOther;

  const QuestionnaireOption({
    required this.value,
    required this.label,
    this.sub,
    this.icon,
    this.categoryId,
    this.isOther = false,
  });
}

enum QuestionnaireInputType { cards, chips, segment, textarea, select, multiSelect, moneyPair }

class QuestionnaireStep {
  final String id;
  final String section;
  final String label;
  final String hint;
  final String? description;
  final QuestionnaireInputType type;
  final bool multi;
  final bool autoNext;
  final List<QuestionnaireOption> options;
  final String? followupWhen;
  final String? followupId;
  final String? followupLabel;
  /// Backend `other_key` for radio/checkbox "Other".
  final String? otherKey;
  final bool fromSubscriptions;
  final bool allowCustomText;
  final String? customTextKey;
  final String? customTextHint;

  const QuestionnaireStep({
    required this.id,
    required this.section,
    required this.label,
    required this.hint,
    this.description,
    required this.type,
    this.multi = false,
    this.autoNext = false,
    this.options = const [],
    this.followupWhen,
    this.followupId,
    this.followupLabel,
    this.otherKey,
    this.fromSubscriptions = false,
    this.allowCustomText = false,
    this.customTextKey,
    this.customTextHint,
  });
}
