import 'package:mybase/core/logger/app_logger.dart';
import 'package:mybase/core/packages/state_management.dart';

/// Base for every Bloc (events → states); errors are logged.
abstract class BaseBloc<E, S> extends StateBloc<E, S> {
  BaseBloc(super.initialState);

  @override
  void onError(Object error, StackTrace stackTrace) {
    AppLogger.error('$runtimeType', error: error, stack: stackTrace);
    super.onError(error, stackTrace);
  }
}
