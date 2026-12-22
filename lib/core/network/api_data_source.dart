import 'package:mybase/core/base/params.dart';
import 'package:mybase/core/logger/app_logger.dart';
import 'package:mybase/core/network/api_service.dart';
import 'package:mybase/core/result/result.dart';

export 'package:mybase/core/network/api_service.dart'
    show ApiAs, ApiMethod;

/// Settings for all data sources.
abstract final class ApiConfig {
  /// ★ The ONE switch: true = every data source returns its fake answer
  /// (no server needed: build screens before the backend is ready).
  static bool useFakeData = false;

  /// How long fake answers take (so you see the loading state).
  static Duration fakeDelay = const Duration(milliseconds: 600);

  // ── Wrapped answers ──
  // Many backends answer like this:
  //   {"status": true, "message": "Done", "data": ..., "meta": {...}}
  // With wrapped, the kit checks status, keeps message and pagination,
  // and gives `as` only the data.

  /// true = EVERY endpoint is wrapped (your whole backend answers like
  /// this). Or set `wrapped: true` on one endpoint.
  static bool wrapped = false;

  /// Change these if your backend uses other names.
  static String statusKey = 'status';
  static String messageKey = 'message';
  static String dataKey = 'data';
  static String metaKey = 'meta';

  /// Reads the page info. Replace it if your "meta" is different.
  static Pagination? Function(dynamic meta) readPagination =
      Pagination.tryParse;
}

/// The base of every endpoint. For the EASY one-line way, use [Endpoint]
/// (core/network/endpoint.dart). Extend this class directly only if you
/// want one class per endpoint (TechLab style).
///
/// One class per endpoint. Write what the endpoint is; the base class does
/// the rest: params → query / body / path, the token, parsing, wrapped
/// answers, fake data, cache and logs. Every call returns a [Result].
///
/// ```dart
/// class FetchShopApiService extends ApiDataSource<List<ProductModel>> {
///   FetchShopApiService._();
///   static final instance = FetchShopApiService._();
///
///   @override
///   String get path => ApiEndpoints.products;
///   @override
///   ApiAs<List<ProductModel>> get as => ApiAs.list(ProductModel.fromJson);
/// }
///
/// final r = await FetchShopApiService.instance(const GetProductsParams());
/// ```
abstract class ApiDataSource<R> {
  // ── What the endpoint is (override these) ──

  /// e.g. '/products' or '/products/{id}' ({id} comes from params.toPath()).
  String get path;

  /// GET by default.
  ApiMethod get method => ApiMethod.get;

  /// What comes back: ApiAs.list(...), ApiAs.object(...). Default: nothing.
  /// When wrapped, it reads only the "data" part.
  ApiAs<R> get as => ApiAs.ignore<R>();

  /// false = sent without the token (login, register, public data).
  bool get auth => true;

  /// Headers only for this endpoint.
  Map<String, String>? get headers => null;

  /// true = the answer is {"status", "message", "data", "meta"}.
  /// null = use ApiConfig.wrapped.
  bool? get wrapped => null;

  // ── Nice extras (optional) ──

  /// A ready answer (already a model), used instead of the server when
  /// [forceFake] or ApiConfig.useFakeData is true.
  R? fakeData(Params params) => null;

  /// The raw JSON a server would send (used before [fakeData]). It goes
  /// through the SAME steps as a real answer: wrapped check + `as`.
  Object? fakeJson(Params params) => null;

  /// This endpoint alone uses fake data (even if ApiConfig.useFakeData is
  /// false), e.g. while its backend is not ready.
  bool get forceFake => false;

  /// GET answers are kept this long and reused (no new request).
  /// null = no cache.
  Duration? get cacheFor => null;

  // ── The call ──

  final Map<String, ({DateTime at, Result<R> result})> _cache = {};

  bool get _useFake => forceFake || ApiConfig.useFakeData;
  bool get _wrapped => wrapped ?? ApiConfig.wrapped;

  /// Calls the endpoint: `await FetchShopApiService.instance(params)`.
  Future<Result<R>> call([Params params = const NoParams()]) async {
    if (_useFake) return _fake(params);

    final key = '${ApiService.fillPath(path, params)}?${params.toQuery()}';
    final ttl = cacheFor;
    final canCache = ttl != null && method == ApiMethod.get;
    if (canCache) {
      final hit = _cache[key];
      if (hit != null && DateTime.now().difference(hit.at) < ttl) {
        AppLogger.debug('cache: $key', runtimeType.toString());
        return hit.result;
      }
    }

    final Result<R> r;
    if (_wrapped) {
      // Take the whole JSON, then unwrap it here.
      final raw = await ApiService.request<dynamic>(
        method,
        path,
        params: params,
        as: ApiAs.raw,
        auth: auth,
        headers: headers,
      );
      r = switch (raw) {
        Ok(:final value) => unwrap(value),
        Err(:final failure) => Err(failure),
      };
    } else {
      r = await ApiService.request<R>(
        method,
        path,
        params: params,
        as: as,
        auth: auth,
        headers: headers,
      );
    }

    if (canCache && r.isOk) _cache[key] = (at: DateTime.now(), result: r);
    return r;
  }

  /// Forget cached answers (e.g. after adding or deleting an item).
  void clearCache() => _cache.clear();

  /// Reads a wrapped answer:
  ///
  /// ```
  /// {"status": true, "message": "Done", "data": [...], "meta": {...}}
  /// {"status": true, "data": {"data": [...], "meta": {...}}}   // also OK
  /// {"status": false, "message": "Wrong code"}                 // → Err
  /// ```
  Result<R> unwrap(dynamic json) {
    if (json is! Map) {
      return const Err(Failure('Unexpected data from the server.'));
    }
    final message = json[ApiConfig.messageKey]?.toString();
    if (!_statusOk(json)) {
      return Err(Failure(message ?? 'Request failed.'));
    }

    var data = json[ApiConfig.dataKey];
    Object? meta = json[ApiConfig.metaKey];
    // Paginated lists are often one level deeper: data → {data, meta}.
    if (data is Map && data[ApiConfig.dataKey] is List) {
      meta ??= data[ApiConfig.metaKey] ?? data;
      data = data[ApiConfig.dataKey];
    }

    try {
      return Ok(
        as.parse(data),
        message: message,
        pagination: ApiConfig.readPagination(meta ?? json),
      );
    } catch (e) {
      return Err(
        Failure(
          data == null
              ? (message ?? 'No data from the server.')
              : 'Unexpected data from the server.',
          error: e,
        ),
      );
    }
  }

  /// No status key = OK. Otherwise true / 1 / "success" / "ok" = OK.
  static bool _statusOk(Map json) {
    if (!json.containsKey(ApiConfig.statusKey)) return true;
    final s = json[ApiConfig.statusKey];
    return s == true || s == 1 || s == 200 || s == 'success' || s == 'ok';
  }

  Future<Result<R>> _fake(Params params) async {
    await Future<void>.delayed(ApiConfig.fakeDelay);
    AppLogger.debug(
      'FAKE ${method.name.toUpperCase()} '
      '${ApiService.fillPath(path, params)} ${params.toQuery()}',
      runtimeType.toString(),
    );
    // A fake server can say "no" like a real one: throw a Failure.
    try {
      final json = fakeJson(params);
      if (json != null) return _wrapped ? unwrap(json) : Ok(as.parse(json));

      final data = fakeData(params);
      if (data == null && null is! R) {
        return Err(Failure('$runtimeType has no fake answer.'));
      }
      return Ok(data as R);
    } on Failure catch (f) {
      return Err(f);
    } catch (e) {
      return Err(Failure('$e', error: e));
    }
  }
}
