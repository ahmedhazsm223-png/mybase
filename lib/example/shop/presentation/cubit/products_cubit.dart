// STEP 8: CUBIT (+ its states in products_state.dart)
// Keeps the filters (category, search, sort), the list and the pagination.
// Every filter change loads page 1 again; loadMore() adds the next page.
// Actions return the Result, so the screen can show r.message (the
// server's "Product added", or the error).

import 'package:mybase/core/base/base_cubit.dart';
import 'package:mybase/core/base/params.dart';
import 'package:mybase/core/result/result.dart';
import 'package:mybase/example/shop/data/repositories/products_repository_impl.dart';
import 'package:mybase/example/shop/domain/entities/product.dart';
import 'package:mybase/example/shop/domain/params/products_params.dart';
import 'package:mybase/example/shop/domain/repositories/products_repository.dart';
import 'package:mybase/example/shop/domain/usecases/products_usecases.dart';

part 'products_state.dart';

class ProductsCubit extends BaseCubit<ProductsState> {
  ProductsCubit([ProductsRepository repo = const ProductsRepositoryImpl()])
    : _getProducts = GetProducts(repo),
      _getProduct = GetProduct(repo),
      _addProduct = AddProduct(repo),
      _updatePrice = UpdatePrice(repo),
      _deleteProduct = DeleteProduct(repo),
      super(const ProductsInitial());

  final GetProducts _getProducts;
  final GetProduct _getProduct;
  final AddProduct _addProduct;
  final UpdatePrice _updatePrice;
  final DeleteProduct _deleteProduct;

  // ── Filters (they become the GET query) ──
  ProductCategory? category;
  String search = '';
  ProductSort sort = ProductSort.name;

  GetProductsParams _params(int page) => GetProductsParams(
    category: category,
    search: search,
    sort: sort,
    page: page,
  );

  List<Product> get _products => state.products;

  // ── Pages (kept in ProductsSuccess) ──

  Pagination? get pagination => switch (state) {
    ProductsSuccess(:final pagination) => pagination,
    _ => null,
  };

  bool get hasMore => pagination?.hasMore ?? false;
  bool _loadingMore = false;

  /// GET /products?…&page=1   Loading → Success or Failure.
  Future<void> load() async {
    safeEmit(const ProductsLoading());
    final r = await _getProducts(_params(1));
    safeEmit(
      r.when(
        ok: (list) => ProductsSuccess(list, pagination: r.pagination),
        err: ProductsFailure.new,
      ),
    );
  }

  /// GET /products?…&page=next, added to the end of the list.
  Future<void> loadMore() async {
    final current = state;
    if (current is! ProductsSuccess || !current.hasMore || _loadingMore) return;
    _loadingMore = true;
    final r = await _getProducts(_params(current.pagination!.nextPage));
    _loadingMore = false;
    if (r case Ok(:final value, :final pagination)) {
      safeEmit(
        ProductsSuccess([..._products, ...value], pagination: pagination),
      );
    }
  }

  /// Keeps the pagination when only the list changes.
  void _emitList(List<Product> products) =>
      safeEmit(ProductsSuccess(products, pagination: pagination));

  void setCategory(ProductCategory? value) {
    category = value;
    load();
  }

  void setSearch(String value) {
    search = value;
    load();
  }

  void setSort(ProductSort value) {
    sort = value;
    load();
  }

  // ── Actions: return the Result (use r.isOk and r.message) ──

  /// GET /products/{id}: fresh details of one product.
  Future<Result<Product>> details(Product p) => _getProduct(IdParams(p.id));

  /// POST /products, then reload (the server decides the order).
  Future<Result<Product>> add({
    required String name,
    required double price,
    required ProductCategory category,
  }) async {
    final r = await _addProduct(
      AddProductParams(name: name, price: price, category: category),
    );
    if (r.isOk) load();
    return r;
  }

  /// PATCH /products/{id}: replace it in the list with the server's answer.
  Future<Result<Product>> updatePrice(Product p, double price) async {
    final r = await _updatePrice(UpdatePriceParams(id: p.id, price: price));
    if (r case Ok(value: final updated)) {
      _emitList([for (final x in _products) x.id == updated.id ? updated : x]);
    }
    return r;
  }

  /// DELETE /products/{id}
  Future<Result<void>> delete(Product p) async {
    final r = await _deleteProduct(IdParams(p.id));
    if (r.isOk) {
      _emitList([..._products.where((x) => x.id != p.id)]);
    }
    return r;
  }
}
