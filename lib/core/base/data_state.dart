import 'package:flutter/foundation.dart';

/// Before, loading, done, failed.
@immutable
sealed class DataState<T> {
  const DataState();

  R when<R>({
    required R Function() initial,
    required R Function() loading,
    required R Function(T data) success,
    required R Function(String message) failure,
  }) => switch (this) {
    DataInitial<T>() => initial(),
    DataLoading<T>() => loading(),
    DataSuccess<T>(:final data) => success(data),
    DataFailure<T>(:final message) => failure(message),
  };

  bool get isLoading => this is DataLoading<T>;
  T? get dataOrNull => switch (this) {
    DataSuccess<T>(:final data) => data,
    _ => null,
  };
}

final class DataInitial<T> extends DataState<T> {
  const DataInitial();
}

final class DataLoading<T> extends DataState<T> {
  const DataLoading();
}

final class DataSuccess<T> extends DataState<T> {
  const DataSuccess(this.data);
  final T data;
}

final class DataFailure<T> extends DataState<T> {
  const DataFailure(this.message);
  final String message;
}
