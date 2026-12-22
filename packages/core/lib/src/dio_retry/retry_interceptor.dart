import 'dart:async';

import 'package:dio/dio.dart';

part 'http_status_codes.dart';

const String _kAuthorization = 'Authorization';

typedef RetryEvaluator = FutureOr<bool> Function(DioException error, int attempt);
typedef AccessTokenGetter = Future<String?> Function();
typedef HasProfileGetter = bool Function();
typedef SessionExpiredFunction = Future<void> Function();
typedef ToNoInternetPageNavigator = Future<void> Function();

/// Sends a failed request again when the failure is temporary, and ends the session on 401/403.
///
/// There is no refresh token, so a 401 is never retried.
class RetryInterceptor extends Interceptor {
  new({
    required this.dio,
    required this.logPrint,
    this.retries = 1,
    required this.accessTokenGetter,
    required this.hasProfileGetter,
    required this.sessionExpiredFunction,
    required this.toNoInternetPageNavigator,
    this.retryDelays = const [Duration(seconds: 1)],
  });

  /// The original dio
  final Dio dio;

  /// Ends the current session (logout)
  final SessionExpiredFunction sessionExpiredFunction;

  /// Access token getter from storage
  final AccessTokenGetter accessTokenGetter;

  /// Whether a user is logged in, even when the token itself is missing
  final HasProfileGetter hasProfileGetter;

  /// ToNoInternetPage navigate
  final ToNoInternetPageNavigator toNoInternetPageNavigator;

  /// For logging purpose
  final void Function(String message) logPrint;

  /// The number of retry in case of an error
  final int retries;

  /// The delays between attempts.
  /// Empty [retryDelays] means no delay.
  ///
  /// If [retries] count more than [retryDelays] count,
  /// the last value of [retryDelays] will be used.
  final List<Duration> retryDelays;

  /// Guard flag so that [sessionExpiredFunction] is only called once
  /// even when multiple parallel requests all receive a 401 or 403.
  bool _isSessionExpiring = false;

  /// Returns true only if the response hasn't been cancelled or got
  /// a bad status code.
  Future<bool> defaultRetryEvaluator(DioException error, int attempt) async {
    bool shouldRetry = false;
    if (error.type == DioExceptionType.badResponse) {
      final int statusCode = error.response?.statusCode ?? 500;
      shouldRetry = isRetryAble(statusCode);
    } else if (error.type == DioExceptionType.connectionError) {
      await toNoInternetPageNavigator();
      shouldRetry = true;
    } else {
      shouldRetry = false;
    }
    return shouldRetry;
  }

  /// A 401 for a login request (wrong password or OTP), or for a token that was already replaced,
  /// says nothing about the active session, so it must not log the user out.
  Future<bool> _isActiveSessionRejected(RequestOptions options) async {
    final String? token = await accessTokenGetter();
    if (token == null || token.isEmpty) {
      return hasProfileGetter();
    }
    return options.headers[_kAuthorization] == 'Bearer $token';
  }

  Future<void> _expireSession(RequestOptions options) async {
    if (_isSessionExpiring) {
      return;
    }
    _isSessionExpiring = true;
    try {
      if (await _isActiveSessionRejected(options)) {
        await sessionExpiredFunction();
      }
    } catch (e, s) {
      // Must not escape: an unhandled error here leaves the request pending forever.
      logPrint('session expire error: $e $s');
    } finally {
      _isSessionExpiring = false;
    }
  }

  /// A request whose session ended while it waited must not be sent again, least of all as another user.
  Future<bool> _canResend(RequestOptions options) async {
    final Object? authorization = options.headers[_kAuthorization];
    if (authorization == null) {
      return true;
    }
    try {
      return authorization == 'Bearer ${await accessTokenGetter()}';
    } catch (e, s) {
      logPrint('access token read error: $e $s');
      return false;
    }
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final int? statusCode = err.response?.statusCode;
    if (statusCode == 401 || statusCode == 403) {
      await _expireSession(err.requestOptions);
      return super.onError(err, handler);
    }
    if (err.requestOptions.disableRetry) {
      return super.onError(err, handler);
    }
    final int attempt = err.requestOptions._attempt + 1;
    final bool shouldRetry = attempt <= retries && await defaultRetryEvaluator(err, attempt);

    if (!shouldRetry) {
      return super.onError(err, handler);
    }

    err.requestOptions._attempt = attempt;
    final Duration delay = _getDelay(attempt);
    logPrint.call(
      '[${err.requestOptions.uri}] An error occurred during request, '
      'trying again '
      '(attempt: $attempt/$retries, '
      'wait ${delay.inMilliseconds} ms, '
      'error: ${err.error})',
    );

    if (delay != Duration.zero) {
      await Future<void>.delayed(delay);
    }
    if (!await _canResend(err.requestOptions)) {
      return super.onError(err, handler);
    }
    try {
      await dio.fetch<void>(err.requestOptions).then((value) => handler.resolve(value));
    } on DioException catch (e, s) {
      logPrint('error: $e $s');
      super.onError(e, handler);
    } on Exception catch (e, s) {
      logPrint('error: $e $s');
      handler.next(err);
    }
  }

  Duration _getDelay(int attempt) {
    if (retryDelays.isEmpty) {
      return Duration.zero;
    }
    return attempt - 1 < retryDelays.length ? retryDelays[attempt - 1] : retryDelays.last;
  }
}

extension RequestOptionsX on RequestOptions {
  static const String _kAttemptKey = 'ro_attempt';
  static const String _kDisableRetryKey = 'ro_disable_retry';

  int get _attempt => (extra[_kAttemptKey] as int?) ?? 0;

  set _attempt(int value) => extra[_kAttemptKey] = value;

  bool get disableRetry => (extra[_kDisableRetryKey] as bool?) ?? false;

  set disableRetry(bool value) => extra[_kDisableRetryKey] = value;
}
