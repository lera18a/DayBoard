import 'package:day_board/l10n/app_localizations.dart';

/// Base type for expected application failures.
///
/// Repositories return these through `Either` instead of throwing.
sealed class AppFailure {
  const AppFailure({this.cause, this.stackTrace});

  final Object? cause;
  final StackTrace? stackTrace;
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure({super.cause, super.stackTrace});
}

final class TimeoutFailure extends AppFailure {
  const TimeoutFailure({super.cause, super.stackTrace});
}

final class UnauthorizedFailure extends AppFailure {
  const UnauthorizedFailure({super.cause, super.stackTrace});
}

final class PaymentRequiredFailure extends AppFailure {
  const PaymentRequiredFailure({super.cause, super.stackTrace});
}

final class QuotaFailure extends AppFailure {
  const QuotaFailure({required this.retryAfterSeconds, super.cause});

  final int retryAfterSeconds;
}

final class ServerFailure extends AppFailure {
  const ServerFailure({required this.statusCode, super.cause});

  final int statusCode;
}

final class InvalidInputFailure extends AppFailure {
  const InvalidInputFailure({super.cause});
}

final class StorageFailure extends AppFailure {
  const StorageFailure({super.cause, super.stackTrace});
}

final class NotFoundFailure extends AppFailure {
  const NotFoundFailure();
}

final class UnavailableFailure extends AppFailure {
  const UnavailableFailure({super.cause, super.stackTrace});
}

final class UnknownFailure extends AppFailure {
  const UnknownFailure({super.cause, super.stackTrace});
}

extension AppFailureL10n on AppFailure {
  String localizedMessage(AppLocalizations l10n) {
    return switch (this) {
      NetworkFailure() => l10n.failureNetwork,
      TimeoutFailure() => l10n.failureTimeout,
      UnauthorizedFailure() => l10n.failureUnauthorized,
      PaymentRequiredFailure() => l10n.failurePaymentRequired,
      QuotaFailure(:final retryAfterSeconds) => l10n.failureQuota(
        retryAfterSeconds,
      ),
      ServerFailure(:final statusCode) => l10n.failureServer(statusCode),
      InvalidInputFailure() => l10n.failureInvalidInput,
      StorageFailure() => l10n.failureStorage,
      NotFoundFailure() => l10n.failureNotFound,
      UnavailableFailure() => l10n.failureUnavailable,
      UnknownFailure() => l10n.failureUnknown,
    };
  }
}
