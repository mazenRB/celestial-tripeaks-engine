part of 'round.dart';

/// Decodes a card list for the Session library.
DecodeResult<List<Card>> decodeRoundCardsInternal(Object? raw, String name) {
  return TriPeaksState._decodeCardList(raw, name);
}

/// Validates a round deck for Session-owned round creation.
void validateRoundDeckInternal(List<Card> deck) {
  TriPeaksState._validateDeck(deck);
}

/// Copies a round state with a restored seed for Session decoding.
TriPeaksState copyRoundStateSeedInternal(
  TriPeaksState state,
  int roundSeed,
) {
  return state._copyWith(roundSeed: roundSeed);
}

/// Restores a round number absent from an older Session snapshot.
TriPeaksState copyRoundStateNumberInternal(
  TriPeaksState state,
  int roundNumber,
) {
  return state._copyWith(roundNumber: roundNumber);
}

/// Checks rank adjacency using the rules owned by the Round library.
bool roundRanksAreAdjacentInternal(
  Rank left,
  Rank right,
  RoundRulesConfig rules,
) {
  return TriPeaksState._areAdjacentRanks(left, right, rules);
}

/// Validates a timer configuration for a Session round count.
String? roundTimerConfigValidationMessageInternal(
  RoundTimerConfig config,
  int roundCount,
) {
  return _roundTimerConfigValidationMessage(config, roundCount);
}
