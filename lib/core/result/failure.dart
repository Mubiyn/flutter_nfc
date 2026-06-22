/// Typed failures for NFC scanner services.
sealed class Failure {
  const Failure(this.message);

  final String message;

  @override
  String toString() => '$runtimeType($message)';

  @override
  bool operator ==(Object other) =>
      other is Failure &&
      other.runtimeType == runtimeType &&
      other.message == message;

  @override
  int get hashCode => Object.hash(runtimeType, message);
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message);
}

final class NfcUnavailableFailure extends Failure {
  const NfcUnavailableFailure(super.message);
}

final class NfcSessionFailure extends Failure {
  const NfcSessionFailure(super.message);
}

final class PlatformFailure extends Failure {
  const PlatformFailure(super.message);
}
