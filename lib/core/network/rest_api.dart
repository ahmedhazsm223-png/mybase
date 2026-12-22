import 'package:mybase/core/base/params.dart';
import 'package:mybase/core/di/services.dart';
import 'package:mybase/core/packages/http_client.dart';
import 'package:mybase/core/result/result.dart';

/// Ready CRUD for one API resource. One line, then everything works:
///
/// ```dart
/// final products = RestApi<Product>('/products', Product.fromJson);
///
/// await products.list(params: const GetProductsParams(page: 2)); // GET /products?page=2
/// await products.get(5);                                // GET    /products/5
/// await products.create(AddProductParams(...));         // POST   /products
/// await products.update(5, EditProductParams(...));     // PUT    /products/5
/// await products.patch(5, PriceParams(99));             // PATCH  /products/5
/// await products.delete(5);                     // DELETE /products/5
/// ```
///
/// Every call returns a [Result]: `.when(ok: ..., err: ...)`.
class RestApi<T> {
  RestApi(
    this.path,
    this.fromJson, {
    ApiClient? client,
    this.listKey,
    this.itemKey,
  }) : _client = client;

  /// e.g. "/products".
  final String path;

  /// Turns one JSON object into [T].
  final T Function(Map<String, dynamic> json) fromJson;

  /// When the list is inside a key, e.g. {"data": [...]} → listKey: 'data'.
  final String? listKey;

  /// When one item is inside a key, e.g. {"data": {...}} → itemKey: 'data'.
  final String? itemKey;

  final ApiClient? _client;
  ApiClient get _api => _client ?? Services.api;

  String _at(Object id) => '$path/$id';

  T _one(dynamic json) {
    final j = itemKey != null && json is Map ? json[itemKey] : json;
    return fromJson(Map<String, dynamic>.from(j as Map));
  }

  List<T> _many(dynamic json) {
    final j = listKey != null && json is Map ? json[listKey] : json;
    return [
      for (final e in j as List) fromJson(Map<String, dynamic>.from(e as Map)),
    ];
  }

  static Map<String, dynamic>? _q(Params? p) {
    final q = p?.toQuery();
    return q == null || q.isEmpty ? null : q;
  }

  /// GET the list. [params].toQuery() goes in the URL.
  Future<Result<List<T>>> list({Params? params}) =>
      _api.get(path, query: _q(params), parse: _many);

  Future<Result<T>> get(Object id, {Params? params}) =>
      _api.get(_at(id), query: _q(params), parse: _one);

  /// POST. [params].toJson() is the body.
  Future<Result<T>> create(Params params) =>
      _api.post(path, body: params.toJson(), parse: _one);

  /// PUT: replace all fields.
  Future<Result<T>> update(Object id, Params params) =>
      _api.put(_at(id), body: params.toJson(), parse: _one);

  /// PATCH: change some fields.
  Future<Result<T>> patch(Object id, Params params) =>
      _api.patch(_at(id), body: params.toJson(), parse: _one);

  Future<Result<void>> delete(Object id) => _api.delete(_at(id), parse: (_) {});

  /// Anything under this resource, e.g. `action('5/cancel')` → POST
  /// /products/5/cancel.
  Future<Result<dynamic>> action(
    String subPath, {
    Object? body,
    String method = 'POST',
  }) => switch (method) {
    'GET' => _api.get('$path/$subPath'),
    'PUT' => _api.put('$path/$subPath', body: body),
    'PATCH' => _api.patch('$path/$subPath', body: body),
    'DELETE' => _api.delete('$path/$subPath', body: body),
    _ => _api.post('$path/$subPath', body: body),
  };
}
