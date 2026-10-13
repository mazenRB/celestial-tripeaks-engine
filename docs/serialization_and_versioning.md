# Serialization and Versioning

Last updated: 2026-10-13

## Rules

- Public payloads include `schemaVersion`.
- Payload families include `type` when a decoder needs explicit discrimination.
- Decoders return `DecodeResult<T>` with typed failures.
- Unsupported schemas return `DecodeFailureCode.unsupportedSchemaVersion`.
- Changes to public payloads need an additive decode path or a schema bump and
  migration plan.

## Public Payload Families

- Core round, session, config, and action payloads.
- Replay and save envelopes.
- Completed-run helper results.
- Optional multiplayer room, match, event, and result payloads.

Multiplayer state is deterministic game data, not transport or backend
metadata. Presence, authenticated identities, reconnect state, and storage
schemas remain application responsibilities.

## Semantic State Validation

Round-state decoding checks the TriPeaks tableau layout, standard-card
placement, and uniqueness across active piles. Undo snapshots use the same
checks as the live round state.

Session-state decoding rejects counters inconsistent with the ruleset or round
results and checks that the current round follows completed-round progress.
Stored round-deck arrays must contain exactly one valid deck per round. Legacy
payloads without `roundsTimedOut` restore the count from round results; a
missing round number in the current round inherits the session round number.
