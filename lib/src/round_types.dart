part of 'round.dart';

/// Typed round-level reducer error codes.
enum TriPeaksErrorCode {
  invalidTableauIndex,
  tableauCardNotRemovable,
  emptyStock,
  roundTimedOut,
  undoDisabled,
  nothingToUndo,
  invalidBonusSlotIndex,
  bonusSlotClosed,
  roundTimerDisabled,
  roundTimerNotStarted,
  roundTimerAlreadyStarted,
  staleRoundTimerUpdate,
  invalidRoundTimerElapsed,
  strikeTimerDisabled,
  strikeTimerNotArmed,
  staleStrikeTimerExpiry,
  timeBonusTimerDisabled,
  timeBonusTimerNotArmed,
  staleTimeBonusExpiry,
}

/// Error codes for hint query failures.
enum HintErrorCode {
  hintDisabled,
  noHintAvailable,
}

/// Typed hint query error.
final class HintError {
  /// Creates a hint error.
  const HintError({
    required this.code,
    required this.message,
  });

  /// Machine-friendly error code.
  final HintErrorCode code;

  /// Human-friendly error message.
  final String message;
}

/// Result for hint query operations.
final class HintResult {
  /// Creates a hint result.
  const HintResult({
    this.moveIndex,
    this.error,
  });

  /// Suggested playable tableau index when successful.
  final int? moveIndex;

  /// Error details when hint is unavailable.
  final HintError? error;

  /// Whether the hint query succeeded.
  bool get isSuccess => error == null;
}

/// Unified lifecycle state for one round.
enum RoundStatus {
  inProgress,
  won,
  lost,
  timedOut,
}

/// A typed reducer error for invalid actions.
final class TriPeaksRuleError {
  /// Creates a rule error.
  const TriPeaksRuleError({
    required this.code,
    required this.message,
  });

  /// Machine-friendly error code.
  final TriPeaksErrorCode code;

  /// Human-friendly error message.
  final String message;
}

/// Result from a non-throwing reducer operation.
final class TriPeaksReduceResult {
  /// Creates a reducer result.
  const TriPeaksReduceResult({
    required this.state,
    required this.scoreDelta,
    required this.scoreBreakdown,
    required this.appliedMultiplier,
    this.peakClearedEvents = const <PeakClearedEvent>[],
    this.error,
  });

  /// The resulting state.
  ///
  /// On failure, this is the original unchanged state.
  final TriPeaksState state;

  /// Score delta applied while processing the action.
  final int scoreDelta;

  /// Component-level explanation for the accepted action's score computation.
  ///
  /// This mirrors the resulting state's [ScoreState.lastBreakdown].
  final ScoreDeltaBreakdown scoreBreakdown;

  /// Multiplier used on the accepted action's scoring computation.
  ///
  /// This mirrors the resulting state's [ScoreState.currentMultiplier].
  final int appliedMultiplier;

  /// Peaks newly cleared by this action and the points awarded for each.
  final List<PeakClearedEvent> peakClearedEvents;

  /// Error details when reduction fails.
  final TriPeaksRuleError? error;

  /// Whether the action was applied successfully.
  bool get isSuccess => error == null;
}
