import 'dart:io';

import 'package:test/test.dart';

const _partsByLibrary = <String, List<String>>{
  'foundation.dart': <String>[
    'model.dart',
    'foundation_decode.dart',
    'foundation_internal.dart',
  ],
  'round.dart': <String>[
    'round_config.dart',
    'round_config_score_config.dart',
    'round_config_score_breakdown.dart',
    'round_config_score_state.dart',
    'round_config_streak.dart',
    'round_config_rules.dart',
    'round_config_timers.dart',
    'round_config_bonus.dart',
    'round_config_hint.dart',
    'query.dart',
    'round_state.dart',
    'round_state_queries.dart',
    'round_state_decode.dart',
    'round_state_decode_helpers.dart',
    'round_reducer.dart',
    'round_reducer_action_handlers.dart',
    'round_reducer_helpers_scoring.dart',
    'round_reducer_helpers_bonus_slots.dart',
    'round_reducer_helpers_streak_strike.dart',
    'serialization_round_actions.dart',
    'round_peak_cleared_event.dart',
    'round_types.dart',
    'round_actions.dart',
    'round_fingerprint.dart',
    'round_internal_bridges.dart',
    'round_action_validation.dart',
    'round_undo_snapshot.dart',
  ],
  'session.dart': <String>[
    'model_daily.dart',
    'mode_bundle.dart',
    'session_types.dart',
    'session_actions.dart',
    'serialization_session_actions.dart',
    'session_state.dart',
    'session_state_decode.dart',
    'daily.dart',
    'deal_policy.dart',
    'deal_policy_solver.dart',
    'session_reducer.dart',
    'game_wrapper.dart',
    'session_fingerprint.dart',
    'session_internal_bridges.dart',
    'replay.dart',
    'replay_action_types.dart',
    'replay_entry_types.dart',
    'session_replay_recording.dart',
  ],
  'replay_library.dart': <String>[
    'replay_runtime.dart',
    'save.dart',
    'serialization.dart',
  ],
  'helpers_library.dart': <String>[
    'helpers.dart',
    'helpers_competition_types.dart',
    'helpers_competition.dart',
    'helpers_score_types.dart',
    'helpers_score_reducer.dart',
  ],
};

String _source(String path) => File(path).readAsStringSync();

void main() {
  test('engine parts have one owner per feature library', () {
    final seenParts = <String>{};

    for (final entry in _partsByLibrary.entries) {
      final libraryPath = 'lib/src/${entry.key}';
      expect(File(libraryPath).existsSync(), isTrue, reason: libraryPath);

      final librarySource = _source(libraryPath);
      for (final part in entry.value) {
        expect(seenParts.add(part), isTrue, reason: '$part has two owners');
        expect(
          librarySource,
          contains("part '$part';"),
          reason: '$part is missing from ${entry.key}',
        );
        expect(
          _source('lib/src/$part'),
          contains("part of '${entry.key}';"),
          reason: '$part does not belong to ${entry.key}',
        );
      }
    }

    final internalBarrel = _source('lib/src/tripeaks_engine_internal.dart');
    expect(
      RegExp(r"^part '(.*)';", multiLine: true).hasMatch(internalBarrel),
      isFalse,
      reason: 'The internal barrel must not own feature parts.',
    );
  });
}
