/// Base class of every params class in the app.
///
/// A params class holds the inputs of one action. Extend it in your feature
/// and override what the action sends:
///
/// - [toQuery]: for GET, goes in the URL → /todos?userId=1&_limit=10
/// - [toJson]:  for POST / PUT / PATCH, sent as the JSON body
///
/// ```dart
/// class GetTodosParams extends Params {
///   const GetTodosParams({this.userId, this.limit = 10});
///   final int? userId;
///   final int limit;
///
///   @override
///   Map<String, dynamic> toQuery() =>
///       {if (userId != null) 'userId': userId, '_limit': limit};
/// }
///
/// // Use it directly:
/// ApiService.request(ApiMethod.get, '/todos',
///     params: const GetTodosParams(userId: 1),
///     as: ApiAs.list(TodoModel.fromJson));
/// ```
abstract class Params {
  const Params();

  /// GET: the URL query. Empty = nothing after "?".
  Map<String, dynamic> toQuery() => const {};

  /// POST / PUT / PATCH: the JSON body. Empty = no body.
  Map<String, dynamic> toJson() => const {};

  /// Values for {names} in the path: '/todos/{id}' + {'id': 5} → '/todos/5'.
  Map<String, Object> toPath() => const {};
}

/// For actions that need no input: `getProfile(const NoParams())`.
class NoParams extends Params {
  const NoParams();
}

/// For actions on one item by its id: `deleteTodo(const IdParams(5))`.
class IdParams extends Params {
  const IdParams(this.id);
  final int id;

  /// Fills {id} in the path.
  @override
  Map<String, Object> toPath() => {'id': id};
}
