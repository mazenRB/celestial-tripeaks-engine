import 'package:celestial_tripeaks/tripeaks_engine.dart';
import 'package:test/test.dart';

void main() {
  group('Semantic state validation', () {
    test('rejects duplicate standard cards in a decoded round', () {
      final map = TriPeaksState.newGame().toMap();
      final tableau = List<dynamic>.from(map['tableau'] as List<dynamic>);
      tableau[1] = tableau[0];
      map['tableau'] = tableau;

      final decoded = TriPeaksState.tryFromMap(map);

      expect(decoded.isSuccess, isFalse);
      expect(decoded.error?.code, DecodeFailureCode.invalidPayload);
    });

    test('rejects duplicate cards in a decoded undo snapshot', () {
      final state = tryReduceTriPeaks(
        TriPeaksState.newGame(),
        const DrawFromStockAction(),
      ).state;
      final map = state.toMap();
      final history = List<dynamic>.from(
        map['undoHistory'] as List<dynamic>,
      );
      final snapshot = Map<String, dynamic>.from(
        history.first as Map<String, dynamic>,
      );
      final tableau = List<dynamic>.from(
        snapshot['tableau'] as List<dynamic>,
      );
      tableau[1] = tableau[0];
      snapshot['tableau'] = tableau;
      history[0] = snapshot;
      map['undoHistory'] = history;

      final decoded = TriPeaksState.tryFromMap(map);

      expect(decoded.isSuccess, isFalse);
      expect(decoded.error?.code, DecodeFailureCode.invalidPayload);
    });

    test('rejects session counters outside the ruleset', () {
      final map = TriPeaksSessionState.newSession(
        ruleset: TriPeaksRuleset.oneRound,
        seed: 42,
      ).toMap();
      map['currentRoundNumber'] = 2;

      final decoded = TriPeaksSessionState.tryFromMap(map);

      expect(decoded.isSuccess, isFalse);
      expect(decoded.error?.code, DecodeFailureCode.invalidPayload);
    });

    test('rejects in-range current round inconsistent with progress', () {
      final map = TriPeaksSessionState.newSession(
        ruleset: TriPeaksRuleset.threeRounds,
        seed: 42,
      ).toMap();
      map['currentRoundNumber'] = 2;

      final decoded = TriPeaksSessionState.tryFromMap(map);

      expect(decoded.isSuccess, isFalse);
      expect(decoded.error?.code, DecodeFailureCode.invalidPayload);
    });

    test('rejects skipped progress even when round numbers agree', () {
      final map = TriPeaksSessionState.newSession(
        ruleset: TriPeaksRuleset.threeRounds,
        seed: 42,
      ).toMap();
      final currentRound = Map<String, dynamic>.from(
        map['currentRound'] as Map<String, dynamic>,
      );
      map['currentRoundNumber'] = 2;
      currentRound['roundNumber'] = 2;
      currentRound['roundSeed'] = 43;
      map['currentRound'] = currentRound;

      final decoded = TriPeaksSessionState.tryFromMap(map);

      expect(decoded.isSuccess, isFalse);
      expect(decoded.error?.code, DecodeFailureCode.invalidPayload);
    });

    test('accepts a completed session after aborting the final round', () {
      var session = TriPeaksSessionState.newSession(
        ruleset: TriPeaksRuleset.threeRounds,
        seed: 42,
      );
      for (var round = 0; round < 3; round++) {
        session = reduceTriPeaksSession(session, const AbortRoundAction());
      }

      final decoded = TriPeaksSessionState.tryFromMap(session.toMap());

      expect(decoded.isSuccess, isTrue);
      expect(decoded.value?.roundsAborted, 3);
    });

    test('rejects a final abort with a conflicting round status', () {
      final session = reduceTriPeaksSession(
        TriPeaksSessionState.newSession(ruleset: TriPeaksRuleset.oneRound),
        const AbortRoundAction(),
      );
      final map = session.toMap();
      final currentRound = Map<String, dynamic>.from(
        map['currentRound'] as Map<String, dynamic>,
      )..['roundStatus'] = 'won';
      map['currentRound'] = currentRound;

      final decoded = TriPeaksSessionState.tryFromMap(map);

      expect(decoded.isSuccess, isFalse);
      expect(decoded.error?.code, DecodeFailureCode.invalidPayload);
    });

    test('rejects a completed result that disagrees with round state', () {
      final session = reduceTriPeaksSession(
        TriPeaksSessionState.newSession(ruleset: TriPeaksRuleset.oneRound),
        const AbortRoundAction(),
      );
      final map = session.toMap();
      final results = List<dynamic>.from(map['roundResults'] as List<dynamic>);
      results[0] = Map<String, dynamic>.from(
        results[0] as Map<String, dynamic>,
      )
        ..['outcome'] = 'won'
        ..remove('abortReason');
      map['roundResults'] = results;
      map['roundsWon'] = 1;
      map['roundsAborted'] = 0;

      final decoded = TriPeaksSessionState.tryFromMap(map);

      expect(decoded.isSuccess, isFalse);
      expect(decoded.error?.code, DecodeFailureCode.invalidPayload);
    });

    test('restores a missing legacy round number from session progress', () {
      final firstRound = TriPeaksSessionState.newSession(
        ruleset: TriPeaksRuleset.threeRounds,
        seed: 42,
      );
      final secondRound = reduceTriPeaksSession(
        firstRound,
        const AbortRoundAction(),
      );
      final map = secondRound.toMap();
      final currentRound = Map<String, dynamic>.from(
        map['currentRound'] as Map<String, dynamic>,
      )..remove('roundNumber');
      map['currentRound'] = currentRound;

      final decoded = TriPeaksSessionState.tryFromMap(map);

      expect(decoded.isSuccess, isTrue);
      expect(decoded.value?.currentRound.roundNumber, 2);
    });

    test('rejects stored round decks with the wrong count', () {
      final map = TriPeaksSessionState.newSession(
        ruleset: TriPeaksRuleset.oneRound,
        seed: 42,
      ).toMap();
      map['roundDecks'] = <dynamic>[];

      final decoded = TriPeaksSessionState.tryFromMap(map);

      expect(decoded.isSuccess, isFalse);
      expect(decoded.error?.code, DecodeFailureCode.invalidPayload);
    });

    test('rejects malformed stored round decks', () {
      final map = TriPeaksSessionState.newSession(
        ruleset: TriPeaksRuleset.oneRound,
        seed: 42,
      ).toMap();
      final incompleteDeck =
          Card.standardDeck().take(51).map((card) => card.toMap()).toList();
      map['roundDecks'] = <dynamic>[incompleteDeck];

      final decoded = TriPeaksSessionState.tryFromMap(map);

      expect(decoded.isSuccess, isFalse);
      expect(decoded.error?.code, DecodeFailureCode.invalidPayload);
    });

    test('rejects special cards in a round deck', () {
      final deck = <Card>[
        const Card.joker(),
        ...Card.standardDeck().skip(1),
      ];

      expect(
        () => TriPeaksState.newGame(deck: deck),
        throwsArgumentError,
      );
    });
  });
}
