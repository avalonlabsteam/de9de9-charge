import 'dart:convert';

/// Turns request and response data into log text: JSON, credentials masked,
/// cut to a readable length.
abstract final class LogSanitizer {
  /// Fields never written to a log (compared case-insensitively).
  static const _secretKeys = {
    'password',
    'token',
    'accesstoken',
    'refreshtoken',
  };

  static const _jsonIndent = JsonEncoder.withIndent('  ');

  /// [data] as text, or null when there is nothing to show.
  static String? format(Object? data, {int maxLength = 4000}) {
    if (data == null) return null;
    String text;
    if (data is Map || data is List) {
      try {
        text = _jsonIndent.convert(mask(data));
      } catch (_) {
        text = data.toString();
      }
    } else {
      text = data.toString().trim();
    }
    if (text.isEmpty) return null;
    return text.length <= maxLength
        ? text
        : '${text.substring(0, maxLength)}\n… (${text.length} chars, cut)';
  }

  /// A copy of [value] with every secret field replaced by `***`.
  static Object? mask(Object? value) {
    if (value is Map) {
      return {
        for (final entry in value.entries)
          entry.key.toString():
              _secretKeys.contains(entry.key.toString().toLowerCase())
              ? '***'
              : mask(entry.value),
      };
    }
    if (value is List) return [for (final item in value) mask(item)];
    return value;
  }
}
