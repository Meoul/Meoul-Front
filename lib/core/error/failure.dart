sealed class Failure implements Exception {
  const Failure(this.message, {this.code, this.statusCode});

  final String message;
  final String? code;
  final int? statusCode;
}

final class NetworkFailure extends Failure {
  const NetworkFailure() : super('네트워크 연결을 확인해 주세요.');
}

final class TimeoutFailure extends Failure {
  const TimeoutFailure() : super('요청 시간이 초과됐어요.');
}

final class CancelledFailure extends Failure {
  const CancelledFailure() : super('요청이 취소됐어요.');
}

final class CertificateFailure extends Failure {
  const CertificateFailure() : super('서버 인증서를 확인할 수 없어요.');
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure(super.message, {super.code, super.statusCode});
}

final class ForbiddenFailure extends Failure {
  const ForbiddenFailure(super.message, {super.code, super.statusCode});
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message, {super.code, super.statusCode});
}

final class ConflictFailure extends Failure {
  const ConflictFailure(super.message, {super.code, super.statusCode});
}

final class RuleFailure extends Failure {
  const RuleFailure(super.message, {super.code, super.statusCode});
}

final class UpdateRequiredFailure extends Failure {
  const UpdateRequiredFailure(super.message, {super.code, super.statusCode});
}

final class RateLimitFailure extends Failure {
  const RateLimitFailure(super.message, {super.code, super.statusCode});
}

final class ServerFailure extends Failure {
  const ServerFailure(super.message, {super.code, super.statusCode});
}

final class UnknownFailure extends Failure {
  const UnknownFailure(super.message, {super.code, super.statusCode});
}
