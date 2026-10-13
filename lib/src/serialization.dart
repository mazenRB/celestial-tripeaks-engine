part of 'replay_library.dart';

/// Returns a deterministic fingerprint of replayed session state.
///
/// If [stepN] is omitted, all replay entries are used.
String replayFingerprint(
  ReplaySession replay, {
  int? stepN,
}) {
  final step = stepN ?? replay.entries.length;
  final state = replayStep(replay, step);
  return sessionFingerprint(state);
}

/// State envelope for schema version 1.
final class StateEnvelopeV1 {
  /// Creates v1 state envelope.
  const StateEnvelopeV1({
    required this.type,
    this.roundState,
    this.sessionState,
  });

  /// Envelope type discriminator.
  final String type;

  /// Round state when [type] is `tripeaks_round_state`.
  final TriPeaksState? roundState;

  /// Session state when [type] is `tripeaks_session_state`.
  final TriPeaksSessionState? sessionState;
}

/// Action envelope for schema version 1.
final class ActionEnvelopeV1 {
  /// Creates v1 action envelope.
  const ActionEnvelopeV1({
    required this.type,
    this.roundAction,
    this.sessionAction,
  });

  /// Envelope type discriminator.
  final String type;

  /// Round action when [type] is `tripeaks_round_action`.
  final TriPeaksAction? roundAction;

  /// Session action when [type] is `tripeaks_session_action`.
  final TriPeaksSessionAction? sessionAction;
}

/// Central state decoder with schema migration hook.
DecodeResult<StateEnvelopeV1> decodeStateEnvelope(Map<String, dynamic> json) {
  final schemaVersion = json['schemaVersion'];
  if (schemaVersion is! int) {
    return const DecodeResult.failure(
      DecodeFailure(
        code: DecodeFailureCode.invalidPayload,
        message: 'schemaVersion must be an int.',
      ),
    );
  }

  if (schemaVersion == _serializationSchemaV1) {
    return _decodeStateEnvelopeV1(json);
  }

  return DecodeResult.failure(
    DecodeFailure(
      code: DecodeFailureCode.unsupportedSchemaVersion,
      message: 'Unsupported schemaVersion $schemaVersion.',
    ),
  );
}

DecodeResult<StateEnvelopeV1> _decodeStateEnvelopeV1(
    Map<String, dynamic> json) {
  final type = json['type'];
  if (type is! String) {
    return const DecodeResult.failure(
      DecodeFailure(
        code: DecodeFailureCode.invalidPayload,
        message: 'State envelope type must be a string.',
      ),
    );
  }

  switch (type) {
    case 'tripeaks_round_state':
      final decoded = TriPeaksState.tryFromMap(json);
      if (!decoded.isSuccess) {
        return DecodeResult.failure(decoded.error!);
      }
      return DecodeResult.success(
        StateEnvelopeV1(type: type, roundState: decoded.value!),
      );

    case 'tripeaks_session_state':
      final decoded = TriPeaksSessionState.tryFromMap(json);
      if (!decoded.isSuccess) {
        return DecodeResult.failure(decoded.error!);
      }
      return DecodeResult.success(
        StateEnvelopeV1(type: type, sessionState: decoded.value!),
      );

    default:
      return DecodeResult.failure(
        DecodeFailure(
          code: DecodeFailureCode.unknownType,
          message: 'Unknown state type "$type".',
        ),
      );
  }
}

/// Central action decoder with schema migration hook.
DecodeResult<ActionEnvelopeV1> decodeActionEnvelope(Map<String, dynamic> json) {
  final schemaVersion = json['schemaVersion'];
  if (schemaVersion is! int) {
    return const DecodeResult.failure(
      DecodeFailure(
        code: DecodeFailureCode.invalidPayload,
        message: 'schemaVersion must be an int.',
      ),
    );
  }

  if (schemaVersion == _serializationSchemaV1) {
    return _decodeActionEnvelopeV1(json);
  }

  return DecodeResult.failure(
    DecodeFailure(
      code: DecodeFailureCode.unsupportedSchemaVersion,
      message: 'Unsupported schemaVersion $schemaVersion.',
    ),
  );
}

DecodeResult<ActionEnvelopeV1> _decodeActionEnvelopeV1(
  Map<String, dynamic> json,
) {
  final type = json['type'];
  if (type is! String) {
    return const DecodeResult.failure(
      DecodeFailure(
        code: DecodeFailureCode.invalidPayload,
        message: 'Action envelope type must be a string.',
      ),
    );
  }

  switch (type) {
    case 'tripeaks_round_action':
      final decoded = tryDecodeRoundAction(json);
      if (!decoded.isSuccess) {
        return DecodeResult.failure(decoded.error!);
      }
      return DecodeResult.success(
        ActionEnvelopeV1(type: type, roundAction: decoded.value!),
      );

    case 'tripeaks_session_action':
      final decoded = tryDecodeSessionAction(json);
      if (!decoded.isSuccess) {
        return DecodeResult.failure(decoded.error!);
      }
      return DecodeResult.success(
        ActionEnvelopeV1(type: type, sessionAction: decoded.value!),
      );

    default:
      return DecodeResult.failure(
        DecodeFailure(
          code: DecodeFailureCode.unknownType,
          message: 'Unknown action type "$type".',
        ),
      );
  }
}
