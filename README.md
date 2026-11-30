# Celestial TriPeaks Engine

A pure Dart TriPeaks engine with deterministic game rules, multi-round sessions,
replay verification, save/load, and completed-run scoring. The engine runs
offline with the Dart SDK and has no external runtime dependencies.

## Public Entry Points

- `tripeaks_engine.dart` — core round and session rules, presets, timers, and
  deterministic game data.
- `tripeaks_replay.dart` — replay recording, reconstruction, and save/load.
- `tripeaks_helpers.dart` — completed-run comparison and neutral score helpers.

## Quick Start

Use a local checkout as a Dart path dependency to resolve the engine with
`dart pub get --offline`. To run the test suite from this repository, first
resolve its development dependencies.

```bash
dart pub get
dart test
```

## Single-Player Usage

```dart
import 'package:celestial_tripeaks/tripeaks_engine.dart';

void main() {
  var session = TriPeaksSessionState.newSession(
    ruleset: TriPeaksRuleset.threeRounds,
    seed: 42,
  );
  final result = tryReduceTriPeaksSession(
    session,
    const PlayRoundAction(DrawFromStockAction()),
  );
  session = result.state;
  print(session.currentRound.scoreState.totalScore);
}
```

## Determinism Contract

Same seed, state, actions, and configuration produce the same game data. The
engine does not read wall-clock time, use transport state, or generate
unseeded randomness. Timer progress and expiry enter as explicit actions.

See the [determinism guide](docs/DETERMINISM.md) and the
[engine API guide](docs/engine_api_guide.md).
