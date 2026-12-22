part of 'products_cubit.dart';

// ALL the states of the Shop screen, in one file:
//   ProductsInitial  → nothing yet
//   ProductsLoading  → show a spinner
//   ProductsSuccess  → show the list (+ pagination for "load more")
//   ProductsFailure  → show the error
//
// "sealed" = the compiler checks that the screen handles every state.

sealed class ProductsState {
  const ProductsState();

  /// One builder per state. Use it in the screen.
  R when<R>({
    required R Function() initial,
    required R Function() loading,
    required R Function(List<Product> products) success,
    required R Function(String message) failure,
  }) => switch (this) {
    ProductsInitial() => initial(),
    ProductsLoading() => loading(),
    ProductsSuccess(:final products) => success(products),
    ProductsFailure(:final message) => failure(message),
  };

  /// The list when Success, otherwise empty.
  List<Product> get products => switch (this) {
    ProductsSuccess(:final products) => products,
    _ => const [],
  };
}

final class ProductsInitial extends ProductsState {
  const ProductsInitial();
}

final class ProductsLoading extends ProductsState {
  const ProductsLoading();
}

final class ProductsSuccess extends ProductsState {
  const ProductsSuccess(this.products, {this.pagination});

  @override
  final List<Product> products;

  /// From the server's "meta". null = no pages.
  final Pagination? pagination;

  bool get hasMore => pagination?.hasMore ?? false;

  /// A copy with other values (e.g. after deleting one product).
  ProductsSuccess copyWith({List<Product>? products, Pagination? pagination}) =>
      ProductsSuccess(
        products ?? this.products,
        pagination: pagination ?? this.pagination,
      );
}

final class ProductsFailure extends ProductsState {
  const ProductsFailure(this.failure);

  /// The typed failure: NetworkFailure, ServerFailure, NotFoundFailure…
  final Failure failure;

  String get message => failure.message;

  /// No internet / slow / server down → show "Try again".
  bool get canRetry => failure.canRetry;
}
