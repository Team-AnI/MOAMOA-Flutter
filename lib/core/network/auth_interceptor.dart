import 'package:dio/dio.dart';

import '../storage/jwt.dart';
import '../storage/token_storage.dart';

/// 인증이 필요 없는 요청(로그인·회원가입·토큰 재발급·비밀번호 찾기)에 붙이는 표시
///
/// `Options(extra: noAuthExtra)` 로 보내면 토큰을 붙이지 않고, 401 이어도 재발급하지 않습니다.
const noAuthExtra = {AuthInterceptor.requiresAuthKey: false};

/// 요청에 액세스 토큰을 붙이고, 에러코드 40101 이면 재발급해 다시 보냅니다. (통신규약 2장, 7-3)
///
/// 재발급 응답의 에러코드 40172(리프레시 토큰 만료·이미 사용됨)이면 토큰을 지우고 [onSessionExpired] 를 호출합니다.
/// 재시도 응답이 다시 40101 이면 토큰을 지우고 [onSessionExpired] 를 호출합니다. (통신규약 2장 1번)
/// 403 은 권한 없음이라 재발급하지 않고 그대로 전달합니다.
/// 서버가 아직 숫자 에러코드를 보내지 않는 경우(code == null)는 HTTP 401 로 재발급합니다.
///
/// [QueuedInterceptor] 라서 여러 요청이 동시에 401 이어도 하나씩 처리합니다.
/// 먼저 처리한 요청이 재발급하면, 뒤의 요청은 바뀐 토큰으로 다시 보내기만 합니다.
/// 요청을 보낸 뒤 로그아웃하거나 다른 계정으로 로그인해 토큰이 바뀌었으면 다시 보내지 않습니다.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required TokenStorage tokenStorage,
    required Dio plainDio,
    required void Function() onSessionExpired,
  }) : _tokenStorage = tokenStorage,
       _plainDio = plainDio,
       _onSessionExpired = onSessionExpired;

  static const requiresAuthKey = 'requiresAuth';

  final TokenStorage _tokenStorage;

  /// 재발급과 다시 보내기에 쓰는 Dio. 이 인터셉터를 붙이지 않아야 서로 기다리며 멈추지 않습니다.
  final Dio _plainDio;
  final void Function() _onSessionExpired;

  /// 이 인터셉터가 마지막으로 재발급하기 전의 액세스 토큰과 재발급한 토큰
  ///
  /// 401 을 받은 요청의 토큰이 [_replacedAccessToken] 이고 저장된 토큰이 [_issuedTokens] 이면
  /// 같은 로그인에서 다른 요청이 먼저 재발급한 것이라 바뀐 토큰으로 다시 보냅니다.
  String? _replacedAccessToken;
  Jwt? _issuedTokens;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (_requiresAuth(options)) {
      try {
        final tokens = await _tokenStorage.read();
        if (tokens != null) _attach(options, tokens.accessToken);
      } catch (_) {
        // 저장소를 읽지 못하면 토큰 없이 보냅니다. 여기서 멈추면 뒤의 요청까지 모두 기다립니다.
        // Exception 뿐 아니라 Error(TypeError·StateError 등)도 받아야 handler 를 반드시 부를 수 있습니다.
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    switch (err.response?.statusCode) {
      case 401:
        if (!_requiresAuth(options)) {
          handler.next(err);
          return;
        }
      default:
        return handler.next(err);
    }
    // 어떤 예외가 나도 handler 를 부릅니다. 부르지 않으면 뒤의 요청까지 모두 멈춥니다.
    try {
      final code = _errorCode(err);
      // 40101 이 아닌 다른 401 코드는 재발급하지 않고 그대로 전달합니다.
      // code 가 null 이면 서버가 아직 숫자 코드를 보내지 않는 경우로, 기존대로 재발급합니다.
      if (code != null && code != 40101) return handler.next(err);

      final tokens = await _tokenStorage.read();
      if (tokens == null) return handler.next(err);

      final sentAuthorization = options.headers['Authorization'];
      var current = tokens;
      if (sentAuthorization == _bearer(tokens.accessToken)) {
        final refreshed = await _refresh(tokens);
        if (refreshed == null) return handler.next(err);
        current = refreshed;
      } else if (!_isRefreshedAfter(sentAuthorization, tokens)) {
        // 보낸 뒤 로그아웃·다른 계정 로그인으로 토큰이 바뀌었으면 다른 계정으로 다시 보내지 않습니다.
        return handler.next(err);
      }

      _attach(options, current.accessToken);
      handler.resolve(await _plainDio.fetch<dynamic>(options));
    } on DioException catch (retryError) {
      final retryCode = _errorCode(retryError);
      // 재시도 후에도 40101(또는 에러코드 미구현 HTTP 401)이면 토큰이 무효 — 삭제 후 로그인 화면으로 이동합니다.
      if (retryCode == 40101 || (retryCode == null && retryError.response?.statusCode == 401)) {
        final savedTokens = await _tokenStorage.read();
        if (savedTokens != null) {
          var sameSession = true;
          try {
            sameSession = await _tokenStorage.clearIfUnchanged(
              refreshToken: savedTokens.refreshToken,
            );
          } finally {
            if (sameSession) _onSessionExpired();
          }
        }
      }
      handler.next(retryError);
    } catch (_) {
      // 토큰 저장소 오류 등은 원래 오류(401)로 넘깁니다. Error 계열도 받아 handler 를 반드시 부릅니다.
      handler.next(err);
    }
  }

  /// 7-3 으로 새 토큰을 받아 저장합니다. 실패하면 null 입니다.
  ///
  /// 40172(리프레시 토큰 만료·이미 사용됨)이면 토큰을 지우고 다시 로그인하게 합니다.
  /// 재발급하는 사이 로그아웃하거나 다른 계정으로 로그인했으면 결과를 저장하거나 지우지 않습니다.
  Future<Jwt?> _refresh(Jwt previous) async {
    try {
      // 공통 응답의 data 는 plainDio 의 ApiResponseInterceptor 가 꺼내 줍니다.
      // 점검 페이지처럼 형식이 다른 본문은 DioException 으로 와서 아래에서 null 이 됩니다.
      final response = await _plainDio.post<dynamic>(
        '/v1/auth/refresh',
        data: {'refreshToken': previous.refreshToken},
      );
      final data = response.data;
      if (data is! Map) return null;
      final accessToken = data['accessToken'];
      final newRefreshToken = data['refreshToken'];
      if (accessToken is! String || newRefreshToken is! String) return null;
      final tokens = Jwt(
        accessToken: accessToken,
        refreshToken: newRefreshToken,
      );
      final saved = await _tokenStorage.saveIfUnchanged(
        refreshToken: previous.refreshToken,
        tokens: tokens,
      );
      if (!saved) return null;
      _replacedAccessToken = previous.accessToken;
      _issuedTokens = tokens;
      return tokens;
    } on DioException catch (e) {
      final code = _errorCode(e);
      // 40172: 리프레시 토큰 만료·이미 사용됨.
      // code == null: 서버가 아직 숫자 코드를 보내지 않는 경우 HTTP 401 로 처리 (하위 호환).
      if (code == 40172 || (code == null && e.response?.statusCode == 401)) {
        // 토큰을 지우지 못해도 다시 로그인해야 한다는 사실은 알립니다.
        var sameSession = true;
        try {
          sameSession = await _tokenStorage.clearIfUnchanged(
            refreshToken: previous.refreshToken,
          );
        } finally {
          if (sameSession) _onSessionExpired();
        }
      }
      return null;
    }
  }

  /// [sentAuthorization] 로 보낸 뒤 같은 로그인에서 이 인터셉터가 재발급해 [stored] 가 됐는지
  bool _isRefreshedAfter(Object? sentAuthorization, Jwt stored) {
    final replacedAccessToken = _replacedAccessToken;
    return replacedAccessToken != null &&
        sentAuthorization == _bearer(replacedAccessToken) &&
        stored == _issuedTokens;
  }

  bool _requiresAuth(RequestOptions options) =>
      options.extra[requiresAuthKey] != false;

  void _attach(RequestOptions options, String accessToken) =>
      options.headers['Authorization'] = _bearer(accessToken);

  String _bearer(String accessToken) => 'Bearer $accessToken';

  /// 응답 본문 `error.code` 를 꺼냅니다. 없거나 int 가 아니면 null 입니다.
  ///
  /// 서버가 코드를 문자열로 보내는 경우는 null 을 반환해 하위 호환 경로로 처리합니다.
  int? _errorCode(DioException err) {
    final data = err.response?.data;
    if (data is! Map) return null;
    final error = data['error'];
    if (error is! Map) return null;
    final code = error['code'];
    return code is int ? code : null;
  }
}
