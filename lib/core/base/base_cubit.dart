import 'package:mybase/core/logger/app_logger.dart';
import 'package:mybase/core/packages/state_management.dart';

/// Base for every Cubit: [safeEmit] ignores emits after close, and errors
/// are logged.
abstract class BaseCubit<S> extends StateCubit<S> {
  BaseCubit(super.initialState);

  void safeEmit(S state) {
    if (!isClosed) emit(state);
  }

  @override
  void onError(Object error, StackTrace stackTrace) {
    AppLogger.error('$runtimeType', error: error, stack: stackTrace);
    super.onError(error, stackTrace);
  }
}
