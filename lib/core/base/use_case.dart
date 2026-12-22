import 'package:mybase/core/base/params.dart';
import 'package:mybase/core/result/result.dart';

export 'package:mybase/core/base/params.dart';

/// One action of the app (domain layer): "get todos", "create order"…
///
/// The Cubit calls use cases; use cases call repositories.
/// [T] is what it returns, [P] its params (a class that extends [Params]).
///
/// ```dart
/// class GetTodos extends UseCase<List<Todo>, GetTodosParams> {
///   const GetTodos(this._repo);
///   final TodosRepository _repo;
///   @override
///   Future<Result<List<Todo>>> call(GetTodosParams p) => _repo.getTodos(p);
/// }
///
/// final r = await getTodos(const GetTodosParams(limit: 10));
/// ```
abstract class UseCase<T, P extends Params> {
  const UseCase();
  Future<Result<T>> call(P params);
}

/// A use case that gives live updates (e.g. watch the cart).
abstract class StreamUseCase<T, P extends Params> {
  const StreamUseCase();
  Stream<T> call(P params);
}
