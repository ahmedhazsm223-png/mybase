import 'package:mybase/core/base/params.dart';
import 'package:mybase/core/network/api_data_source.dart';

export 'package:mybase/core/network/api_data_source.dart'
    show ApiAs, ApiConfig, ApiMethod;

/// The EASY way: one endpoint = one line. Put all endpoints of a feature
/// in one class:
///
/// ```dart
/// abstract final class ShopApi {
///   static final fetch = Endpoint.get(ApiEndpoints.products,
///       as: ApiAs.list(ProductModel.fromJson));
///   static final add = Endpoint.post(ApiEndpoints.products,
///       as: ApiAs.object(ProductModel.fromJson));
///   static final toggle = Endpoint.patch(ApiEndpoints.product);   // '/products/{id}'
///   static final delete = Endpoint.delete(ApiEndpoints.product);
/// }
///
/// final r = await ShopApi.fetch(const GetProductsParams());   // Result<List<ProductModel>>
/// await ShopApi.delete(const IdParams(5));                  // DELETE /products/5
/// ```
///
/// Options (all optional):
/// - `as:`       what comes back (ApiAs.list / ApiAs.object). Not set = nothing.
/// - `auth:`     false = no token (login, register).
/// - `cacheFor:` GET answers reused for this long.
/// - `wrapped:`  true = {"status", "message", "data", "meta"}: checks
///               status, keeps r.message and r.pagination.
/// - `fake:`     fake answer (a model) when fake data is on.
/// - `fakeJson:` fake raw JSON, read like a real answer (better).
/// - `forceFake:` this endpoint always uses `fake` (backend not ready).
/// - `headers:`  headers only for this endpoint.
class Endpoint<R> extends ApiDataSource<R> {
  Endpoint(
    this.method,
    this.path, {
    ApiAs<R>? as,
    this.auth = true,
    this.headers,
    this.cacheFor,
    this.forceFake = false,
    R? Function(Params params)? fake,
    Object? Function(Params params)? fakeJson,
    this.wrapped,
  }) : _as = as,
       _fake = fake,
       _fakeJson = fakeJson;

  /// GET: params.toQuery() goes in the URL.
  Endpoint.get(
    String path, {
    ApiAs<R>? as,
    bool auth = true,
    Map<String, String>? headers,
    Duration? cacheFor,
    bool forceFake = false,
    R? Function(Params params)? fake,
    Object? Function(Params params)? fakeJson,
    bool? wrapped,
  }) : this(
         ApiMethod.get,
         path,
         as: as,
         auth: auth,
         headers: headers,
         cacheFor: cacheFor,
         forceFake: forceFake,
         fake: fake,
         fakeJson: fakeJson,
         wrapped: wrapped,
       );

  /// POST: params.toJson() is the body.
  Endpoint.post(
    String path, {
    ApiAs<R>? as,
    bool auth = true,
    Map<String, String>? headers,
    bool forceFake = false,
    R? Function(Params params)? fake,
    Object? Function(Params params)? fakeJson,
    bool? wrapped,
  }) : this(
         ApiMethod.post,
         path,
         as: as,
         auth: auth,
         headers: headers,
         forceFake: forceFake,
         fake: fake,
         fakeJson: fakeJson,
         wrapped: wrapped,
       );

  /// PUT: replace all fields (body = params.toJson()).
  Endpoint.put(
    String path, {
    ApiAs<R>? as,
    bool auth = true,
    Map<String, String>? headers,
    bool forceFake = false,
    R? Function(Params params)? fake,
    Object? Function(Params params)? fakeJson,
    bool? wrapped,
  }) : this(
         ApiMethod.put,
         path,
         as: as,
         auth: auth,
         headers: headers,
         forceFake: forceFake,
         fake: fake,
         fakeJson: fakeJson,
         wrapped: wrapped,
       );

  /// PATCH: change some fields (body = params.toJson()).
  Endpoint.patch(
    String path, {
    ApiAs<R>? as,
    bool auth = true,
    Map<String, String>? headers,
    bool forceFake = false,
    R? Function(Params params)? fake,
    Object? Function(Params params)? fakeJson,
    bool? wrapped,
  }) : this(
         ApiMethod.patch,
         path,
         as: as,
         auth: auth,
         headers: headers,
         forceFake: forceFake,
         fake: fake,
         fakeJson: fakeJson,
         wrapped: wrapped,
       );

  /// DELETE: usually '/items/{id}' with IdParams.
  Endpoint.delete(
    String path, {
    ApiAs<R>? as,
    bool auth = true,
    Map<String, String>? headers,
    bool forceFake = false,
    R? Function(Params params)? fake,
    Object? Function(Params params)? fakeJson,
    bool? wrapped,
  }) : this(
         ApiMethod.delete,
         path,
         as: as,
         auth: auth,
         headers: headers,
         forceFake: forceFake,
         fake: fake,
         fakeJson: fakeJson,
         wrapped: wrapped,
       );

  @override
  final ApiMethod method;

  @override
  final String path;

  @override
  final bool auth;

  @override
  final Map<String, String>? headers;

  @override
  final Duration? cacheFor;

  @override
  final bool forceFake;

  @override
  final bool? wrapped;

  final ApiAs<R>? _as;
  final R? Function(Params params)? _fake;
  final Object? Function(Params params)? _fakeJson;

  /// No `as:` = the answer is not read (returns null).
  @override
  ApiAs<R> get as => _as ?? ApiAs.ignore<R>();

  @override
  R? fakeData(Params params) => _fake?.call(params);

  @override
  Object? fakeJson(Params params) => _fakeJson?.call(params);
}
