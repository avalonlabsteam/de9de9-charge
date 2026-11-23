/// Lenient readers for API answers: a missing or mistyped field gives a
/// default instead of a crash on the sales floor.
extension JsonRead on Map<String, dynamic> {
  String string(String key) {
    final v = this[key];
    return v is String ? v : (v?.toString() ?? '');
  }

  String? stringOrNull(String key) {
    final v = this[key];
    if (v == null) return null;
    final s = v is String ? v : v.toString();
    return s.isEmpty ? null : s;
  }

  int integer(String key, {int fallback = 0}) => integerOrNull(key) ?? fallback;

  int? integerOrNull(String key) {
    final v = this[key];
    if (v is num) return v.toInt();
    if (v is String) return num.tryParse(v)?.toInt();
    return null;
  }

  /// A number that may come as an int or a decimal (a rate: 10, 7.5).
  num? numberOrNull(String key) {
    final v = this[key];
    if (v is num) return v;
    if (v is String) return num.tryParse(v);
    return null;
  }

  bool boolean(String key, {bool fallback = false}) {
    final v = this[key];
    return v is bool ? v : fallback;
  }

  /// An ISO 8601 instant (`2026-11-18T14:02:11Z`).
  DateTime? instant(String key) {
    final v = this[key];
    return v is String ? DateTime.tryParse(v) : null;
  }

  /// A `DateOnly` (`yyyy-MM-dd`) as a calendar date at local midnight, so it
  /// prints as the same day everywhere.
  DateTime? dateOnly(String key) {
    final v = this[key];
    if (v is! String || v.length < 10) return null;
    final parsed = DateTime.tryParse(v.substring(0, 10));
    return parsed == null
        ? null
        : DateTime(parsed.year, parsed.month, parsed.day);
  }

  Map<String, dynamic>? object(String key) {
    final v = this[key];
    return v is Map<String, dynamic> ? v : null;
  }

  List<Map<String, dynamic>> objects(String key) {
    final v = this[key];
    if (v is! List) return const [];
    return v.whereType<Map<String, dynamic>>().toList(growable: false);
  }
}
