// STEP 6b: REPOSITORY (implementation): HOW, with the endpoints.

import 'package:mybase/core/base/params.dart';
import 'package:mybase/core/result/result.dart';
import 'package:mybase/example/shop/data/shop_api.dart';
import 'package:mybase/example/shop/domain/entities/product.dart';
import 'package:mybase/example/shop/domain/params/products_params.dart';
import 'package:mybase/example/shop/domain/repositories/products_repository.dart';

class ProductsRepositoryImpl implements ProductsRepository {
  const ProductsRepositoryImpl();

  @override
  Future<Result<List<Product>>> getProducts(GetProductsParams params) =>
      ShopApi.products(params);

  @override
  Future<Result<Product>> getProduct(IdParams params) =>
      ShopApi.product(params);

  @override
  Future<Result<Product>> addProduct(AddProductParams params) =>
      ShopApi.add(params);

  @override
  Future<Result<Product>> updatePrice(UpdatePriceParams params) =>
      ShopApi.updatePrice(params);

  @override
  Future<Result<void>> deleteProduct(IdParams params) => ShopApi.delete(params);
}
