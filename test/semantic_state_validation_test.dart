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
