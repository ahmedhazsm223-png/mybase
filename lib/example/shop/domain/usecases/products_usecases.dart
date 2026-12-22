// STEP 7: USE CASES: one action each, with the shop's rules.
// Rules here are checked BEFORE anything is sent to the server.

import 'package:mybase/core/base/use_case.dart';
import 'package:mybase/core/result/result.dart';
import 'package:mybase/example/shop/domain/entities/product.dart';
import 'package:mybase/example/shop/domain/params/products_params.dart';
import 'package:mybase/example/shop/domain/repositories/products_repository.dart';

/// Shop rules, in one place.
abstract final class ShopRules {
  static const minPrice = 1.0;
  static const maxPrice = 10000.0;
  static const maxNameLength = 40;

  /// null = OK, otherwise the message to show.
  static String? checkPrice(double price) {
    if (price < minPrice) return 'The price must be at least $minPrice EGP.';
    if (price > maxPrice) return 'The price is too high.';
    return null;
  }
}

class GetProducts extends UseCase<List<Product>, GetProductsParams> {
  const GetProducts(this._repo);
  final ProductsRepository _repo;

  @override
  Future<Result<List<Product>>> call(GetProductsParams params) =>
      _repo.getProducts(params);
}

class GetProduct extends UseCase<Product, IdParams> {
  const GetProduct(this._repo);
  final ProductsRepository _repo;

  @override
  Future<Result<Product>> call(IdParams params) => _repo.getProduct(params);
}

class AddProduct extends UseCase<Product, AddProductParams> {
  const AddProduct(this._repo);
  final ProductsRepository _repo;

  @override
  Future<Result<Product>> call(AddProductParams params) async {
    final name = params.name.trim();
    if (name.isEmpty) return const Err(Failure('Write the product name.'));
    if (name.length > ShopRules.maxNameLength) {
      return const Err(Failure('The name is too long.'));
    }
    final priceError = ShopRules.checkPrice(params.price);
    if (priceError != null) return Err(Failure(priceError));
    return _repo.addProduct(params);
  }
}

class UpdatePrice extends UseCase<Product, UpdatePriceParams> {
  const UpdatePrice(this._repo);
  final ProductsRepository _repo;

  @override
  Future<Result<Product>> call(UpdatePriceParams params) async {
    final priceError = ShopRules.checkPrice(params.price);
    if (priceError != null) return Err(Failure(priceError));
    return _repo.updatePrice(params);
  }
}

class DeleteProduct extends UseCase<void, IdParams> {
  const DeleteProduct(this._repo);
  final ProductsRepository _repo;

  @override
  Future<Result<void>> call(IdParams params) => _repo.deleteProduct(params);
}
