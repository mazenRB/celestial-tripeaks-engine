/// Session state, actions, progression, and daily game composition.
library;

import 'dart:convert';

import 'foundation.dart';
import 'round.dart';

part 'model_daily.dart';
part 'session_types.dart';
part 'session_actions.dart';
part 'mode_bundle.dart';
part 'serialization_session_actions.dart';
part 'session_state.dart';
part 'session_state_decode.dart';
part 'daily.dart';
part 'deal_policy.dart';
part 'deal_policy_solver.dart';
part 'session_reducer.dart';
part 'game_wrapper.dart';
part 'session_fingerprint.dart';
part 'session_internal_bridges.dart';
part 'replay.dart';
part 'replay_action_types.dart';
part 'replay_entry_types.dart';
part 'session_replay_recording.dart';

const int _serializationSchemaV1 = 1;
