part of 'round.dart';

/// Returns the stable deterministic fingerprint for [state].
String stateFingerprint(TriPeaksState state) {
  return fingerprintMapInternal(state.toMap());
}
