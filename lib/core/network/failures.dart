import 'package:equatable/equatable.dart';

sealed class Failure extends Equatable {
  const Failure();

  @override
  List<Object?> get props => const [];
}

class OfflineFailure extends Failure {
  const OfflineFailure();
}

class NetworkFailure extends Failure {
  const NetworkFailure();
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure();
}

class InvalidCredentialsFailure extends Failure {
  const InvalidCredentialsFailure();
}

/// حد تاني غيّر نفس الطلب (rowVersion قديم) — لازم نعيد التحميل.
class ConflictFailure extends Failure {
  const ConflictFailure();
}

class ServerFailure extends Failure {
  final String? messageAr;
  final String? messageEn;
  final String? errorCode;
  final int? statusCode;

  const ServerFailure({
    this.messageAr,
    this.messageEn,
    this.errorCode,
    this.statusCode,
  });

  /// الرسالة باللغة المطلوبة، ولو مش موجودة باللغة التانية.
  String? message(String languageCode) {
    final preferred = languageCode == 'ar' ? messageAr : messageEn;
    final other = languageCode == 'ar' ? messageEn : messageAr;
    if (preferred?.isNotEmpty ?? false) return preferred;
    if (other?.isNotEmpty ?? false) return other;
    return null;
  }

  @override
  List<Object?> get props => [messageAr, messageEn, errorCode, statusCode];
}

class UnexpectedFailure extends Failure {
  const UnexpectedFailure();
}
