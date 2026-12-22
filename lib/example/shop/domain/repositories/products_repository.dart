// STEP 6a: REPOSITORY (interface): WHAT the shop needs.

import 'package:mybase/core/base/params.dart';
import 'package:mybase/core/result/result.dart';
import 'package:mybase/example/shop/domain/entities/product.dart';
import 'package:mybase/example/shop/domain/params/products_params.dart';

abstract interface class ProductsRepository {
  Future<Result<List<Product>>> getProducts(GetProductsParams params);
  Future<Result<Product>> getProduct(IdParams params);
  Future<Result<Product>> addProduct(AddProductParams params);
  Future<Result<Product>> updatePrice(UpdatePriceParams params);
  Future<Result<void>> deleteProduct(IdParams params);
}
