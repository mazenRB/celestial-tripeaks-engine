part of 'session.dart';

/// Base type for all session-level actions.
sealed class TriPeaksSessionAction {
  const TriPeaksSessionAction();
}

/// Action that applies a single in-round action.
final class PlayRoundAction extends TriPeaksSessionAction {
  /// Creates a play action for one [action] in the current round.
  const PlayRoundAction(this.action);

  /// The in-round action to apply.
  final TriPeaksAction action;

  /// Serializes action to JSON-friendly map.
  Map<String, dynamic> toMap() => sessionActionToMap(this);
}

/// Action that starts the next round.
final class StartNextRoundAction extends TriPeaksSessionAction {
  /// Creates a next-round action.
  const StartNextRoundAction();

  /// Serializes action to JSON-friendly map.
  Map<String, dynamic> toMap() => sessionActionToMap(this);
}

/// Action that aborts the active round.
final class AbortRoundAction extends TriPeaksSessionAction {
  /// Creates an abort action.
  ///
  /// If [reason] is omitted, [AbortReason.userSkip] is used.
  const AbortRoundAction({this.reason});

  /// Optional reason for aborting.
  final AbortReason? reason;

  /// Serializes action to JSON-friendly map.
  Map<String, dynamic> toMap() => sessionActionToMap(this);
}
