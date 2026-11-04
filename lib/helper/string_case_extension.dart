extension TitleCaseExtension on String {
  /// Title-cases each whitespace-separated word. Hyphenated tokens are title-cased
  /// per segment (e.g. `jean-luc` → `Jean-Luc`).
  String toTitleCase() {
    final trimmed = trim();
    if (trimmed.isEmpty) return trimmed;

    return trimmed
        .split(RegExp(r'\s+'))
        .map(_titleCaseToken)
        .join(' ');
  }

  /// Converts slug-like variation keys (`ac-repair`, `ac_repair`) into Title Case labels.
  String toVariationTitleCase() {
    return replaceAll(RegExp(r'[-_]+'), ' ').toTitleCase();
  }
}

extension NullableTitleCaseExtension on String? {
  String? toTitleCaseOrNull() {
    final value = this;
    if (value == null) return null;
    return value.toTitleCase();
  }

  String toTitleCaseOrEmpty() => this?.toTitleCase() ?? '';

  String toVariationTitleCaseOrEmpty() => this?.toVariationTitleCase() ?? '';
}

/// Safely title-cases a JSON string field (handles null / non-string values).
String? titleCaseFromJson(dynamic value) {
  if (value == null) return null;
  final text = value.toString().trim();
  if (text.isEmpty || text.toLowerCase() == 'null') return null;
  return text.toTitleCase();
}

String _titleCaseToken(String token) {
  if (token.isEmpty) return token;
  if (token.contains('-')) {
    return token.split('-').map(_titleCaseWord).join('-');
  }
  return _titleCaseWord(token);
}

String _titleCaseWord(String word) {
  if (word.isEmpty) return word;
  if (word.length == 1) return word.toUpperCase();
  return '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}';
}
