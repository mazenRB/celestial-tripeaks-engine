part of 'round.dart';

DecodeResult<List<Card>> _decodeCardListFromRaw(Object? raw, String name) {
  if (raw is! List<dynamic>) {
    return DecodeResult.failure(
      DecodeFailure(
        code: DecodeFailureCode.invalidPayload,
        message: '$name must be a list.',
      ),
    );
  }
  final cards = <Card>[];
  for (final item in raw) {
    if (item is! Map<String, dynamic>) {
      return DecodeResult.failure(
        DecodeFailure(
          code: DecodeFailureCode.invalidPayload,
          message: '$name items must be maps.',
        ),
      );
    }
    final decoded = Card.tryFromMap(item);
    if (!decoded.isSuccess) {
      return DecodeResult.failure(decoded.error!);
    }
    cards.add(decoded.value!);
  }
  return DecodeResult.success(List<Card>.unmodifiable(cards));
}
