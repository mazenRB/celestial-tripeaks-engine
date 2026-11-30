# Architecture Overview

Last updated: 2026-11-30

The package separates deterministic game mechanics, session progression,
replay verification, and completed-run helpers. These APIs run offline with
only the Dart SDK.

## Public Entry Points

- `tripeaks_engine.dart` owns round/session rules, presets, scoring, and
  deterministic timer actions.
- `tripeaks_replay.dart` records attempts, reconstructs sessions, and encodes
  and validates save envelopes for rounds, sessions, and replays.
- `tripeaks_helpers.dart` compares and aggregates completed independent runs.

## Engine and Application Responsibilities

The engine owns serializable game data, seed and deal generation, deterministic
reducers, round and session progression, and replay validation. Applications
provide the seed or date, submit explicit timer actions, display state, and
decide where to store save payloads.

## Determinism

Every state transition is derived from its prior state, action, seed, and
configuration. No reducer reads wall-clock time or uses unseeded randomness.
Public state, action, replay, and result payloads are versioned and serializable.
