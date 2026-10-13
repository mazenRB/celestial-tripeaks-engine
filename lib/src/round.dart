/// Round configuration, state, actions, and deterministic mechanics.
library;

import 'dart:math';

import 'foundation.dart';

part 'round_config.dart';
part 'round_config_score_config.dart';
part 'round_config_score_breakdown.dart';
part 'round_config_score_state.dart';
part 'round_config_streak.dart';
part 'round_config_rules.dart';
part 'round_config_timers.dart';
part 'round_config_bonus.dart';
part 'round_config_hint.dart';
part 'query.dart';
part 'round_state.dart';
part 'round_state_queries.dart';
part 'round_state_decode.dart';
part 'round_state_decode_helpers.dart';
part 'round_reducer.dart';
part 'round_reducer_action_handlers.dart';
part 'round_reducer_helpers_scoring.dart';
part 'round_reducer_helpers_bonus_slots.dart';
part 'round_reducer_helpers_streak_strike.dart';
part 'serialization_round_actions.dart';
part 'round_peak_cleared_event.dart';
part 'round_types.dart';
part 'round_actions.dart';
part 'round_fingerprint.dart';
part 'round_internal_bridges.dart';
part 'round_action_validation.dart';
part 'round_undo_snapshot.dart';

const int _serializationSchemaV1 = 1;
