part of 'foundation.dart';

/// Computes the stable fingerprint for a canonical JSON map.
///
/// Feature libraries use this helper to keep their public fingerprint
/// functions consistent.
String fingerprintMapInternal(Map<String, dynamic> map) {
  final canonical = jsonEncode(_canonicalizeJsonValue(map));
  final hash = _fnv1a32Full(canonical);
  return hash.toRadixString(16).padLeft(8, '0');
}

/// Hashes a seed input into the non-negative range used by daily deals.
int fnv1a32SeedInternal(String input) {
  return _fnv1a32Full(input) & 0x7FFFFFFF;
}

Object? _canonicalizeJsonValue(Object? value) {
  switch (value) {
    case null:
      return null;
    case bool():
    case num():
    case String():
      return value;
    case List<dynamic>():
      return value
          .map<Object?>((item) => _canonicalizeJsonValue(item))
          .toList(growable: false);
    case Map<dynamic, dynamic>():
      final entries = value.entries
          .map((entry) => (entry.key.toString(), entry.value))
          .toList(growable: false)
        ..sort((a, b) => a.$1.compareTo(b.$1));
      final output = <String, Object?>{};
      for (final entry in entries) {
        output[entry.$1] = _canonicalizeJsonValue(entry.$2);
      }
      return output;
    default:
      throw StateError('Unsupported canonical JSON value type: $value');
  }
}

int _fnv1a32Full(String input) {
  var hash = 0x811C9DC5;
  for (final byte in utf8.encode(input)) {
    hash ^= byte;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}
