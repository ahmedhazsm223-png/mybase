import 'package:mybase/core/result/pagination.dart';

export 'package:mybase/core/result/pagination.dart';

/// Why something failed, in words a screen can show.
///
/// The kit gives a TYPED failure, so the screen can react:
///
/// ```dart
/// switch (failure) {
///   NetworkFailure() || TimeoutFailure() => showRetryButton(),
///   UnauthorizedFailure() => goToLogin(),
///   ValidationFailure(:final errors) => showFieldErrors(errors),
///   _ => showMessage(failure.message),
/// }
/// ```
class Failure {
  const Failure(this.message, {this.code, this.error});

  final String message;

  /// HTTP status or your own code, if any.
  final int? code;
  final Object? error;

  /// Worth a "Try again" button (no internet, slow, server down).
  bool get canRetry => false;

  @override
  String toString() => '$runtimeType($code): $message';
}

/// No internet, or the server can't be reached.
class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'No internet connection.',
    Object? error,
  ]) : super(error: error);

  @override
  bool get canRetry => true;
}

/// The server took too long.
class TimeoutFailure extends Failure {
  const TimeoutFailure([
    super.message = 'The server is taking too long. Try again.',
    Object? error,
  ]) : super(error: error);

  @override
  bool get canRetry => true;
}

/// 401: not signed in, or the token expired and could not be refreshed.
class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([
    super.message = 'Please sign in again.',
    Object? error,
  ]) : super(code: 401, error: error);
}

/// 403: signed in, but not allowed.
class ForbiddenFailure extends Failure {
  const ForbiddenFailure([
    super.message = 'You are not allowed to do this.',
    Object? error,
  ]) : super(code: 403, error: error);
}

/// 404: the item does not exist.
class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Not found.', Object? error])
    : super(code: 404, error: error);
}

/// 422 (or 400 with "errors"): some fields are wrong.
///
/// Server: {"message": "Invalid data", "errors": {"email": ["Already taken"]}}
/// ```dart
/// failure.errors['email']        // ["Already taken"]
/// failure.firstError('email')    // "Already taken" (for a TextField)
/// ```
class ValidationFailure extends Failure {
  const ValidationFailure(
    super.message, {
    this.errors = const {},
    super.code = 422,
    super.error,
  });

  /// Field name → its messages.
  final Map<String, List<String>> errors;

  String? firstError(String field) {
    final list = errors[field];
    return list == null || list.isEmpty ? null : list.first;
  }
}

/// 5xx: a problem on the server.
class ServerFailure extends Failure {
  const ServerFailure([
    super.message = 'Server error. Try again later.',
    int? code,
    Object? error,
  ]) : super(code: code, error: error);

  @override
  bool get canRetry => true;
}

/// The request was cancelled (e.g. the user left the screen).
class CancelledFailure extends Failure {
  const CancelledFailure([super.message = 'Cancelled.', Object? error])
    : super(error: error);
}

/// The result of a job that can fail: [Ok] with a value or [Err] with a
/// [Failure]. Repositories return this instead of throwing.
///
/// ```dart
/// final r = await repo.fetchUser();
/// r.when(ok: (user) => ..., err: (f) => showError(f.message));
/// ```
sealed class Result<T> {
  const Result();

  /// Runs [job] and turns any thrown error into [Err].
  static Future<Result<T>> guard<T>(
    Future<T> Function() job, {
    Failure Function(Object error)? onError,
  }) async {
    try {
      return Ok(await job());
    } catch (e) {
      return Err(onError?.call(e) ?? Failure('$e', error: e));
    }
  }

  R when<R>({
    required R Function(T value) ok,
    required R Function(Failure failure) err,
  }) => switch (this) {
    Ok<T>(:final value) => ok(value),
    Err<T>(:final failure) => err(failure),
  };

  bool get isOk => this is Ok<T>;

  /// Ok: the server's message (wrapped answers), e.g. "Saved".
  /// Err: the error message. Good for a snackbar either way.
  String? get message => switch (this) {
    Ok<T>(:final message) => message,
    Err<T>(:final failure) => failure.message,
  };

  /// Page info (wrapped answers with "meta"), or null.
  Pagination? get pagination => switch (this) {
    Ok<T>(:final pagination) => pagination,
    Err<T>() => null,
  };
  T? get valueOrNull => switch (this) {
    Ok<T>(:final value) => value,
    Err<T>() => null,
  };
}

final class Ok<T> extends Result<T> {
  const Ok(this.value, {this.message, this.pagination});
  final T value;

  /// From wrapped answers: {"message": ...} and {"meta": {...}}.
  @override
  final String? message;
  @override
  final Pagination? pagination;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);
  final Failure failure;
}
