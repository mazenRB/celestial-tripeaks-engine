import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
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

const _libraryPrefix = 'lib/';
const _packagePrefix = 'package:celestial_tripeaks/';

final _coreFiles = <String>{
  'lib/tripeaks_engine.dart',
  'lib/tripeaks_replay.dart',
  'lib/tripeaks_helpers.dart',
  'lib/src/tripeaks_engine_internal.dart',
  for (final library in _partsByLibrary.keys) 'lib/src/$library',
  for (final parts in _partsByLibrary.values)
    for (final part in parts) 'lib/src/$part',
};

Uri _packageUri(String file) =>
    Uri.parse('$_packagePrefix${file.substring(_libraryPrefix.length)}');

Iterable<StringLiteral> _dependencyUris(CompilationUnit unit) sync* {
  for (final directive in unit.directives) {
    if (directive is UriBasedDirective) yield directive.uri;
    if (directive case PartOfDirective(uri: final uri?)) yield uri;
    if (directive is NamespaceDirective) {
      for (final configuration in directive.configurations) {
        yield configuration.uri;
      }
    }
  }
}

void main() {
  test('lib contains only the public core entrypoints and owned sources', () {
    final entries = Directory('lib').listSync(
      recursive: true,
      followLinks: false,
    );
    expect(entries.whereType<Link>().map((link) => link.uri.path), isEmpty);

    final dartFiles = entries
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .map((file) => file.uri.path);

    expect(dartFiles, unorderedEquals(_coreFiles));
  });

  test('core directives depend only on core sources and offline SDK APIs', () {
    final allowed = <Uri>{
      Uri.parse('dart:convert'),
      Uri.parse('dart:math'),
      ..._coreFiles.map(_packageUri),
    };

    for (final file in _coreFiles) {
      final unit = parseString(content: _source(file), path: file).unit;
      for (final literal in _dependencyUris(unit)) {
        final uri = literal.stringValue;
        expect(
          uri == null ? null : _packageUri(file).resolve(uri),
          isIn(allowed),
          reason: '$file references ${uri ?? literal.toSource()}',
        );
      }
    }
  });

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
