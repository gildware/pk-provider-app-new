/// Strips Google Open Location Codes (Plus Codes) from address strings.
class PlusCodeHelper {
  /// Matches codes like `Q4R4+R9R` or `8Q7XQ4R4+R9R`.
  static final RegExp _plusCodePattern = RegExp(
    r'\b[A-Z0-9]{4,8}\+[A-Z0-9]{2,7}\b',
    caseSensitive: false,
  );

  /// Removes Plus Codes so only the human-readable address parts remain.
  static String strip(String? address) {
    if (address == null) return '';
    final trimmed = address.trim();
    if (trimmed.isEmpty) return '';

    final withoutCodes = trimmed.replaceAll(_plusCodePattern, '');
    return withoutCodes
        .split(',')
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .join(', ');
  }
}
