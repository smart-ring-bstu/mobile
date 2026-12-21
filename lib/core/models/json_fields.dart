String field(Map<String, dynamic> j, String key) {
  final v = j[key] as String;
  if (v.trim().isEmpty) throw FormatException(key);
  return v;
}

Iterable<T> records<T>(
  Object? raw,
  T Function(Map<String, dynamic>) parse,
) sync* {
  if (raw is! List) return;
  for (final item in raw) {
    try {
      yield parse(item as Map<String, dynamic>);
    } on FormatException {
      continue;
    } on TypeError {
      continue;
    } on ArgumentError {
      continue;
    }
  }
}
