// The ONLY file that imports flutter_bloc.
// To move to another state package, rewrite these names here.
import 'package:flutter_bloc/flutter_bloc.dart' as bloc;

export 'package:flutter_bloc/flutter_bloc.dart'
    show ReadContext, WatchContext, SelectContext;

typedef StateCubit<S> = bloc.Cubit<S>;
typedef StateBloc<E, S> = bloc.Bloc<E, S>;
typedef StateEmitter<S> = bloc.Emitter<S>;
typedef StateSource<S> = bloc.StateStreamable<S>;
typedef AppBlocProvider<T extends bloc.StateStreamableSource<Object?>> =
    bloc.BlocProvider<T>;
typedef AppMultiBlocProvider = bloc.MultiBlocProvider;
typedef AppBlocBuilder<B extends bloc.StateStreamable<S>, S> =
    bloc.BlocBuilder<B, S>;
typedef AppBlocListener<B extends bloc.StateStreamable<S>, S> =
    bloc.BlocListener<B, S>;
typedef AppBlocConsumer<B extends bloc.StateStreamable<S>, S> =
    bloc.BlocConsumer<B, S>;
typedef AppBlocSelector<B extends bloc.StateStreamable<S>, S, T> =
    bloc.BlocSelector<B, S, T>;
// ─────────────────────────────────────────────────────────────────────────
// SWITCH TO GETX (ready, turned off)
//
// 1. pubspec.yaml: uncomment `get: ^4.7.2` (and remove flutter_bloc).
// 2. Delete everything above this box and uncomment the code below.
// 3. Screens keep using StateCubit / AppBlocBuilder / context.read<T>().
//
// import 'package:flutter/widgets.dart';
// import 'package:get/get.dart';
//
// /// A Cubit made from a GetX controller: same emit / state / close.
// abstract class StateCubit<S> extends GetxController {
//   StateCubit(S initial) : _state = initial.obs;
//   final Rx<S> _state;
//   bool _closed = false;
//
//   S get state => _state.value;
//   Stream<S> get stream => _state.stream;
//   bool get isClosed => _closed;
//
//   @protected
//   void emit(S state) => _state.value = state;
//
//   void onError(Object error, StackTrace stackTrace) {}
//
//   Future<void> close() async {
//     _closed = true;
//     onClose();
//   }
// }
//
// /// Puts the controller in GetX so the widgets below can find it.
// class AppBlocProvider<T extends StateCubit<Object?>> extends StatelessWidget {
//   AppBlocProvider({super.key, required T Function(BuildContext) create,
//       required this.child}) : _create = create;
//   AppBlocProvider.value({super.key, required T value, required this.child})
//       : _create = ((_) => value);
//   final T Function(BuildContext) _create;
//   final Widget child;
//
//   @override
//   Widget build(BuildContext context) {
//     if (!Get.isRegistered<T>()) Get.put<T>(_create(context));
//     return child;
//   }
// }
//
// /// Rebuilds when the state changes.
// class AppBlocBuilder<B extends StateCubit<S>, S> extends StatelessWidget {
//   const AppBlocBuilder({super.key, required this.builder, this.buildWhen});
//   final Widget Function(BuildContext, S) builder;
//   final bool Function(S previous, S current)? buildWhen;
//
//   @override
//   Widget build(BuildContext context) =>
//       Obx(() => builder(context, Get.find<B>().state));
// }
//
// /// `context.read<T>()` keeps working.
// extension ReadContext on BuildContext {
//   T read<T extends GetxController>() => Get.find<T>();
// }
// ─────────────────────────────────────────────────────────────────────────
