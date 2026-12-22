import 'package:mybase/core/base/params.dart';
import 'package:mybase/core/di/services.dart';
import 'package:mybase/core/packages/http_client.dart';
import 'package:mybase/core/result/result.dart';

/// The HTTP method.
enum ApiMethod { get, post, put, patch, delete }

/// What the answer is: a list of models, one model, or nothing you need.
///
/// ```dart
/// ApiAs.list(ProductModel.fromJson)     // → List<ProductModel>
/// ApiAs.object(ProductModel.fromJson)   // → ProductModel
/// ApiAs.none                         // → nothing (DELETE, PATCH…)
/// ```
///
/// [key]: when the server wraps the data, e.g. {"data": [...]} → key: 'data'.
class ApiAs<R> {
  const ApiAs._(this.parse);

  final R Function(dynamic json) parse;

  static ApiAs<List<T>> list<T>(
    T Function(Map<String, dynamic>) fromJson, {
    String? key,
  }) => ApiAs._(
    (j) => [
      for (final e in _unwrap(j, key) as List)
        fromJson(Map<String, dynamic>.from(e as Map)),
    ],
  );

  static ApiAs<T> object<T>(
    T Function(Map<String, dynamic>) fromJson, {
    String? key,
  }) => ApiAs._(
    (j) => fromJson(Map<String, dynamic>.from(_unwrap(j, key) as Map)),
  );

  /// The answer is not needed (or not JSON).
  static const ApiAs<void> none = ApiAs<void>._(_ignore);

  /// Like [none] for any type: the answer is not read (gives null).
  static ApiAs<R> ignore<R>() => ApiAs<R>._((_) => null as R);

  /// The raw JSON (Map, List, number…).
  static const ApiAs<dynamic> raw = ApiAs<dynamic>._(_same);

  static dynamic _unwrap(dynamic j, String? key) =>
      key != null && j is Map ? j[key] : j;
  static void _ignore(dynamic _) {}
  static dynamic _same(dynamic j) => j;
}

/// ONE method for every API call: the method, the path, the params, and
/// what the answer is (list / object / none).
///
/// - GET / DELETE → `params.toQuery()` in the URL
/// - POST / PUT / PATCH → `params.toJson()` as the body
/// - `{id}` in the path → filled from `params.toPath()`
///
/// ```dart
/// ApiService.request(ApiMethod.get, '/products',
///     params: const GetProductsParams(search: 'phone'),
///     as: ApiAs.list(ProductModel.fromJson));          // Result<List<ProductModel>>
///
/// ApiService.request(ApiMethod.delete, '/products/{id}',
///     params: const IdParams(5));                    // DELETE /products/5
/// ```
///
/// For an app with many endpoints, write one [ApiDataSource] per endpoint
/// (core/network/api_data_source.dart): it adds fake data, cache and more.
abstract final class ApiService {
  static ApiClient get _api => Services.api;

  static Future<Result<R>> request<R>(
    ApiMethod method,
    String path, {
    Params params = const NoParams(),
    ApiAs<R>? as,
    bool auth = true,
    Map<String, String>? headers,
  }) => _api.send(
    method.name,
    fillPath(path, params),
    query: _orNull(params.toQuery()),
    body: method == ApiMethod.get ? null : _orNull(params.toJson()),
    auth: auth,
    headers: headers,
    parse: (as ?? ApiAs.ignore<R>()).parse,
  );

  /// '/products/{id}' + IdParams(5) → '/products/5'.
  static String fillPath(String path, Params params) {
    final values = params.toPath();
    if (values.isEmpty) return path;
    return path.replaceAllMapped(
      RegExp(r'\{(\w+)\}'),
      (m) => '${values[m[1]] ?? m[0]}',
    );
  }

  static Map<String, dynamic>? _orNull(Map<String, dynamic> m) =>
      m.isEmpty ? null : m;

  // ── Files ──

  /// Sends files (multipart). [params].toJson() adds the other fields.
  static Future<Result<R>> upload<R>(
    String path, {
    required Map<String, String> files,
    Params params = const NoParams(),
    ApiAs<R>? as,
    void Function(double progress)? onProgress,
  }) => _api.upload(
    fillPath(path, params),
    files: files,
    fields: _orNull(params.toJson()),
    onProgress: onProgress,
    parse: (as ?? ApiAs.ignore<R>()).parse,
  );

  static Future<Result<String>> download(
    String url,
    String savePath, {
    void Function(double progress)? onProgress,
  }) => _api.download(url, savePath, onProgress: onProgress);

  // ── Login ──

  /// Sent as "Authorization: Bearer token" with every request that has
  /// auth: true (the default). null = signed out.
  static void setToken(String? token) => _api.setToken(token);

  /// Token refresh. On a 401, [refresh] runs ONCE (even if many requests
  /// failed together), saves the new token, and the requests are sent
  /// again. Return null when there is no new token → [onExpired].
  ///
  /// ```dart
  /// ApiService.setTokenRefresh(
  ///   refresh: () async {
  ///     final r = await AuthApi.refresh(RefreshParams(await storage.refreshToken));
  ///     return r.valueOrNull?.accessToken;   // null → onExpired
  ///   },
  ///   onExpired: () => router.go('/login'),
  /// );
  /// ```
  /// The refresh endpoint must use `auth: false`.
  static void setTokenRefresh({
    required Future<String?> Function() refresh,
    void Function()? onExpired,
  }) => _api.setTokenRefresh(refresh, onExpired: onExpired);

  static void setHeader(String name, String? value) =>
      _api.setHeader(name, value);
}
