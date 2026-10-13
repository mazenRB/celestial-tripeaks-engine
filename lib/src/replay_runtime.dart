part of 'replay_library.dart';

/// Rebuilds final session state by replaying accepted entries only.
TriPeaksSessionState replayToState(ReplaySession replay) {
  return replayStep(replay, replay.entries.length);
}

/// Rebuilds state after first [count] replay entries.
///
/// Only entries with `accepted=true` are applied.
TriPeaksSessionState replayStep(ReplaySession replay, int count) {
  if (count < 0 || count > replay.entries.length) {
    throw RangeError.range(count, 0, replay.entries.length, 'count');
  }

  var state = TriPeaksSessionState.newSession(
    ruleset: replay.ruleset,
    seed: replay.seed,
    scoreConfig: replay.scoreConfig,
    roundRulesConfig: replay.roundRulesConfig,
    roundTimerConfig: replay.roundTimerConfig,
    undoConfig: replay.undoConfig,
    streakConfig: replay.streakConfig,
    strikeTimerConfig: replay.strikeTimerConfig,
    bonusSlotsConfig: replay.bonusSlotsConfig,
  );

  final ordered = replay.entries.take(count).toList(growable: false)
    ..sort((a, b) => a.sequence.compareTo(b.sequence));

  for (final entry in ordered) {
    if (!entry.accepted) {
      continue;
    }
    final result = tryReduceTriPeaksSession(
      state,
      entry.action.toSessionAction(),
      tick: entry.tick,
    );
    state = result.state;
  }

  return state;
}
