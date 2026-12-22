extension StringX on String {
  /// Empty or only spaces.
  bool get isBlank => trim().isEmpty;
  bool get isNotBlank => !isBlank;

  String get capitalized =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';

  bool get isEmail => RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$').hasMatch(trim());

  /// Egyptian mobile number (01xxxxxxxxx).
  bool get isEgyptPhone => RegExp(r'^01[0125]\d{8}$').hasMatch(trim());

  /// Text cut to [max] characters with "…".
  String ellipsis(int max) =>
      length <= max ? this : '${substring(0, max).trimRight()}…';
}

extension NullableStringX on String? {
  bool get isNullOrBlank => this == null || this!.trim().isEmpty;
}
