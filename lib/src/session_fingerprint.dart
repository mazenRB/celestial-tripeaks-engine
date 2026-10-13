part of 'session.dart';

/// Returns a stable deterministic fingerprint for a full [state] session.
String sessionFingerprint(TriPeaksSessionState state) {
  return fingerprintMapInternal(state.toMap());
}
