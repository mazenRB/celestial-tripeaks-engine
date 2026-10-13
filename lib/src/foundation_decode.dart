part of 'foundation.dart';

/// Typed decode failure codes.
enum DecodeFailureCode {
  unsupportedSchemaVersion,
  invalidPayload,
  unknownType,
}

/// Typed decode failure details.
final class DecodeFailure {
  /// Creates decode failure details.
  const DecodeFailure({
    required this.code,
    required this.message,
  });

  /// Machine-friendly error code.
  final DecodeFailureCode code;

  /// Human-friendly error message.
  final String message;
}

/// Typed decode result.
final class DecodeResult<T> {
  /// Creates a successful decode result.
  const DecodeResult.success(this.value)
      : error = null,
        isSuccess = true;

  /// Creates a failed decode result.
  const DecodeResult.failure(this.error)
      : value = null,
        isSuccess = false;

  /// The decoded value on success.
  final T? value;

  /// Failure details when decoding fails.
  final DecodeFailure? error;

  /// Whether decoding succeeded.
  final bool isSuccess;
}
