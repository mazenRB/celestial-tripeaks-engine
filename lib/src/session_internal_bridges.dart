part of 'session.dart';

/// Copies the active round into [state] for Match initialization.
TriPeaksSessionState copySessionStateForMatchInternal(
  TriPeaksSessionState state, {
  required TriPeaksState currentRound,
}) {
  return state._copyWith(currentRound: currentRound);
}
