// The ONLY file that imports dio.
import 'package:dio/dio.dart';
import 'package:mybase/core/logger/app_logger.dart';
import 'package:mybase/core/result/result.dart';

/// Turns JSON into your model, e.g. `Post.fromJson`.
typedef JsonParser<T> = T Function(dynamic json);

/// Talks to a web API. Every call returns a [Result] and never throws.
///
/// ```dart
/// final r = await Services.api.get('/posts', parse: (j) =>
///     [for (final e in j as List) Post.fromJson(e)]);
/// await Services.api.post('/posts', body: post.toJson());
/// await Services.api.patch('/posts/1', body: {'title': 'New'});
/// await Services.api.put('/posts/1', body: post.toJson());
/// await Services.api.delete('/posts/1');
/// ```
abstract interface class ApiClient {
  /// Read.
  Future<Result<T>> get<T>(
    String path, {
    Map<String, dynamic>? query,
    JsonParser<T>? parse,
  });

  /// Create.
  Future<Result<T>> post<T>(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    JsonParser<T>? parse,
  });

  /// Replace all fields (full update).
  Future<Result<T>> put<T>(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    JsonParser<T>? parse,
  });

  /// Change some fields (partial update).
  Future<Result<T>> patch<T>(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    JsonParser<T>? parse,
  });

  /// Remove.
  Future<Result<T>> delete<T>(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    JsonParser<T>? parse,
  });

  /// Sends files as multipart/form-data. [files]: field name → local path.
  /// [onProgress] gets 0..1.
  Future<Result<T>> upload<T>(
    String path, {
    required Map<String, String> files,
    Map<String, dynamic>? fields,
    void Function(double progress)? onProgress,
    JsonParser<T>? parse,
  });

  /// Saves a file from [url] to [savePath].
  Future<Result<String>> download(
    String url,
    String savePath, {
    void Function(double progress)? onProgress,
  });

  /// Any method in one call. [auth] false = this request goes WITHOUT the
  /// token (login, register, public lists). [headers] only for this request.
  Future<Result<T>> send<T>(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Object? body,
    bool auth = true,
    Map<String, String>? headers,
    JsonParser<T>? parse,
  });

  /// Sent with every request from now on (null removes it).
  void setToken(String? token);

  /// On a 401: [refresh] gets a new token, and the request is sent again
  /// (once). Many requests at the same time share ONE refresh.
  /// [refresh] returns null (or throws) → [onExpired] (e.g. go to login).
  void setTokenRefresh(
    Future<String?> Function()? refresh, {
    void Function()? onExpired,
  });

  /// Any other header for every request (null removes it).
  void setHeader(String name, String? value);
}

class DioApiClient implements ApiClient {
  DioApiClient({
    required String baseUrl,
    Duration timeout = const Duration(seconds: 20),
    this.retries = 1,
    bool logRequests = true,
  }) : _dio = Dio(
         BaseOptions(
           baseUrl: baseUrl,
           connectTimeout: timeout,
           receiveTimeout: timeout,
           sendTimeout: timeout,
           headers: {'Accept': 'application/json'},
         ),
       ) {
    // Adds the token, unless the request says auth: false.
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (o, h) {
          final token = _token;
          if (token != null && o.extra['auth'] != false) {
            o.headers['Authorization'] = 'Bearer $token';
          }
          h.next(o);
        },
        onError: _onError,
      ),
    );
    if (logRequests) {
      _dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, h) {
            AppLogger.debug('→ ${o.method} ${o.uri}', 'api');
            h.next(o);
          },
          onResponse: (r, h) {
            AppLogger.debug(
              '← ${r.statusCode} ${r.requestOptions.method} ${r.requestOptions.uri}',
              'api',
            );
            h.next(r);
          },
          onError: (e, h) {
            AppLogger.warning(
              '✗ ${e.response?.statusCode ?? e.type.name} ${e.requestOptions.uri}',
              'api',
            );
            h.next(e);
          },
        ),
      );
    }
  }

  final Dio _dio;

  /// Extra tries after a timeout or lost connection (not after 4xx/5xx).
  final int retries;

  String? _token;

  @override
  void setToken(String? token) => _token = token;

  // ── Token refresh ──

  Future<String?> Function()? _refresh;
  void Function()? _onExpired;

  /// The refresh that is running now (shared by all waiting requests).
  Future<String?>? _refreshing;

  @override
  void setTokenRefresh(
    Future<String?> Function()? refresh, {
    void Function()? onExpired,
  }) {
    _refresh = refresh;
    _onExpired = onExpired;
  }

  /// 401 on a request with the token → refresh once → send it again.
  Future<void> _onError(DioException e, ErrorInterceptorHandler h) async {
    final o = e.requestOptions;
    final refresh = _refresh;
    if (e.response?.statusCode != 401 ||
        refresh == null ||
        o.extra['auth'] == false || // login / refresh calls themselves
        o.extra['retried'] == true) {
      return h.next(e);
    }

    final running = _refreshing ??= _runRefresh(refresh);
    final token = await running;
    if (identical(_refreshing, running)) _refreshing = null;
    if (token == null) {
      _onExpired?.call();
      return h.next(e);
    }

    try {
      o.extra['retried'] = true;
      o.headers['Authorization'] = 'Bearer $token';
      h.resolve(await _dio.fetch<dynamic>(o));
    } on DioException catch (again) {
      h.next(again);
    }
  }

  Future<String?> _runRefresh(Future<String?> Function() refresh) async {
    try {
      AppLogger.info('token expired → refreshing', 'api');
      final token = await refresh();
      _token = token;
      return token;
    } catch (err) {
      AppLogger.warning('token refresh failed: $err', 'api');
      _token = null;
      return null;
    }
  }

  @override
  Future<Result<T>> send<T>(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Object? body,
    bool auth = true,
    Map<String, String>? headers,
    JsonParser<T>? parse,
  }) => _send(
    () => _dio.request<dynamic>(
      path,
      data: body,
      queryParameters: query,
      options: Options(
        method: method.toUpperCase(),
        headers: headers,
        extra: {'auth': auth},
      ),
    ),
    parse,
  );

  @override
  void setHeader(String name, String? value) {
    if (value == null) {
      _dio.options.headers.remove(name);
    } else {
      _dio.options.headers[name] = value;
    }
  }

  @override
  Future<Result<T>> get<T>(
    String path, {
    Map<String, dynamic>? query,
    JsonParser<T>? parse,
  }) => _send(() => _dio.get<dynamic>(path, queryParameters: query), parse);

  @override
  Future<Result<T>> post<T>(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    JsonParser<T>? parse,
  }) => _send(
    () => _dio.post<dynamic>(path, data: body, queryParameters: query),
    parse,
  );

  @override
  Future<Result<T>> put<T>(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    JsonParser<T>? parse,
  }) => _send(
    () => _dio.put<dynamic>(path, data: body, queryParameters: query),
    parse,
  );

  @override
  Future<Result<T>> patch<T>(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    JsonParser<T>? parse,
  }) => _send(
    () => _dio.patch<dynamic>(path, data: body, queryParameters: query),
    parse,
  );

  @override
  Future<Result<T>> delete<T>(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    JsonParser<T>? parse,
  }) => _send(
    () => _dio.delete<dynamic>(path, data: body, queryParameters: query),
    parse,
  );

  @override
  Future<Result<T>> upload<T>(
    String path, {
    required Map<String, String> files,
    Map<String, dynamic>? fields,
    void Function(double progress)? onProgress,
    JsonParser<T>? parse,
  }) async {
    // A new FormData each try (a sent one can't be sent again).
    Future<FormData> form() async => FormData.fromMap({
      ...?fields,
      for (final e in files.entries)
        e.key: await MultipartFile.fromFile(e.value),
    });
    return _send(
      () async => _dio.post<dynamic>(
        path,
        data: await form(),
        onSendProgress:
            onProgress == null
                ? null
                : (sent, total) {
                  if (total > 0) onProgress(sent / total);
                },
      ),
      parse,
    );
  }

  @override
  Future<Result<String>> download(
    String url,
    String savePath, {
    void Function(double progress)? onProgress,
  }) => _send(
    () => _dio.download(
      url,
      savePath,
      onReceiveProgress:
          onProgress == null
              ? null
              : (got, total) {
                if (total > 0) onProgress(got / total);
              },
    ),
    (_) => savePath,
  );

  Future<Result<T>> _send<T>(
    Future<Response<dynamic>> Function() call,
    JsonParser<T>? parse,
  ) async {
    for (var attempt = 0; ; attempt++) {
      try {
        final r = await call();
        final data = r.data;
        return Ok(parse != null ? parse(data) : data as T);
      } on DioException catch (e) {
        final canRetry =
            attempt < retries &&
            (e.type == DioExceptionType.connectionTimeout ||
                e.type == DioExceptionType.receiveTimeout ||
                e.type == DioExceptionType.connectionError);
        if (canRetry) continue;
        return Err(_failure(e));
      } catch (e) {
        // Usually the JSON didn't match the model in `parse`.
        return Err(Failure('Unexpected data from the server.', error: e));
      }
    }
  }

  /// Turns a Dio error into a TYPED failure (see core/result/result.dart).
  /// Uses the server's {"message": "..."} when there is one.
  static Failure _failure(DioException e) {
    final code = e.response?.statusCode;
    final data = e.response?.data;
    final server =
        data is Map && data['message'] is String
            ? data['message'] as String
            : null;

    return switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.sendTimeout => TimeoutFailure(
        server ?? 'The server is taking too long. Try again.',
        e,
      ),
      DioExceptionType.connectionError => NetworkFailure(
        'No internet connection.',
        e,
      ),
      DioExceptionType.cancel => CancelledFailure('Cancelled.', e),
      DioExceptionType.badResponse => switch (code) {
        401 => UnauthorizedFailure(server ?? 'Please sign in again.', e),
        403 => ForbiddenFailure(server ?? 'You are not allowed to do this.', e),
        404 => NotFoundFailure(server ?? 'Not found.', e),
        422 => _validation(data, server, 422, e),
        400 when data is Map && data['errors'] is Map => _validation(
          data,
          server,
          400,
          e,
        ),
        final c? when c >= 500 => ServerFailure(
          server ?? 'Server error. Try again later.',
          c,
          e,
        ),
        409 => Failure(server ?? 'This already exists.', code: 409, error: e),
        429 => Failure(
          server ?? 'Too many requests. Wait a little.',
          code: 429,
          error: e,
        ),
        _ => Failure(server ?? 'Request failed ($code).', code: code, error: e),
      },
      _ => Failure(server ?? 'Something went wrong.', code: code, error: e),
    };
  }

  /// {"message": "...", "errors": {"email": ["Taken"], "name": "Required"}}
  static ValidationFailure _validation(
    dynamic data,
    String? server,
    int code,
    Object error,
  ) {
    final raw = data is Map ? data['errors'] : null;
    final errors = <String, List<String>>{
      if (raw is Map)
        for (final MapEntry(:key, :value) in raw.entries)
          '$key': value is List ? [for (final v in value) '$v'] : ['$value'],
    };
    final first = errors.values.expand((l) => l).firstOrNull;
    return ValidationFailure(
      server ?? first ?? 'Some fields are not valid.',
      errors: errors,
      code: code,
      error: error,
    );
  }
}
