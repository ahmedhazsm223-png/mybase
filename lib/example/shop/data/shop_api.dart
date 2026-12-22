// STEP 5: ENDPOINTS: one line each, written like a real API.
//
// wrapped: true → the answer is {"status", "message", "data", "meta"}.
//   The kit checks status, gives only "data" to ProductModel.fromJson,
//   and keeps r.message and r.pagination.
//
// forceFake + fakeJson → the fake server's raw JSON goes through the SAME
//   steps as a real answer (wrapped check + parsing).
//
// Real backend ready? Delete forceFake and fakeJson. Nothing else changes.
// (If ALL your endpoints are wrapped, set ApiConfig.wrapped = true in main
// and delete `wrapped: true` here.)

import 'package:mybase/core/base/params.dart';
import 'package:mybase/core/network/api_endpoints.dart';
import 'package:mybase/core/network/endpoint.dart';
import 'package:mybase/example/shop/data/fake/products_fake_server.dart';
import 'package:mybase/example/shop/data/models/product_model.dart';

abstract final class ShopApi {
  static ProductsFakeServer get _server => ProductsFakeServer.instance;

  /// `{id}` from the params, like the real path.
  static int _id(Params p) => p.toPath()['id']! as int;

  /// GET /products?…&page=1   → a list + r.pagination
  static final products = Endpoint.get(
    ApiEndpoints.products,
    as: ApiAs.list(ProductModel.fromJson),
    wrapped: true,
    forceFake: true,
    fakeJson: (p) => _server.getAll(p.toQuery()),
  );

  /// GET /products/{id}   → one product
  static final product = Endpoint.get(
    ApiEndpoints.product,
    as: ApiAs.object(ProductModel.fromJson),
    wrapped: true,
    forceFake: true,
    fakeJson: (p) => _server.getOne(_id(p)),
  );

  /// POST /products   → the new product + r.message "Product added"
  static final add = Endpoint.post(
    ApiEndpoints.products,
    as: ApiAs.object(ProductModel.fromJson),
    wrapped: true,
    forceFake: true,
    fakeJson: (p) => _server.add(p.toJson()),
  );

  /// PATCH /products/{id}   → the updated product
  static final updatePrice = Endpoint.patch(
    ApiEndpoints.product,
    as: ApiAs.object(ProductModel.fromJson),
    wrapped: true,
    forceFake: true,
    fakeJson: (p) => _server.patch(_id(p), p.toJson()),
  );

  /// DELETE /products/{id}   → no data, only r.message
  static final delete = Endpoint<void>.delete(
    ApiEndpoints.product,
    wrapped: true,
    forceFake: true,
    fakeJson: (p) => _server.delete(_id(p)),
  );
}
