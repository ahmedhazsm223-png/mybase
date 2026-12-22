import 'package:mybase/core/base/base_cubit.dart';
import 'package:mybase/core/base/data_state.dart';
import 'package:mybase/core/result/result.dart';

/// Generic Cubit for "load something and show it".
///
/// ```dart
/// class PostsCubit extends DataCubit<List<Post>> {
///   PostsCubit(this._repo);
///   final PostsRepository _repo;
///   Future<void> load() => runResult(_repo.fetchPosts);
/// }
/// ```
abstract class DataCubit<T> extends BaseCubit<DataState<T>> {
  DataCubit() : super(const DataInitial());

  /// For jobs that may throw.
  Future<void> run(Future<T> Function() job) async {
    safeEmit(DataLoading<T>());
    try {
      safeEmit(DataSuccess<T>(await job()));
    } catch (e) {
      safeEmit(DataFailure<T>('$e'));
    }
  }

  /// For repositories that return a [Result].
  Future<void> runResult(Future<Result<T>> Function() job) async {
    safeEmit(DataLoading<T>());
    final r = await job();
    safeEmit(
      r.when(
        ok: (v) => DataSuccess<T>(v),
        err: (f) => DataFailure<T>(f.message),
      ),
    );
  }
}
