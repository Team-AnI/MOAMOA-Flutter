import 'package:dio/dio.dart';

import 'api_response_x.dart';

/// 성공 응답 { success, data, error, timestamp } 에서 data 만 넘깁니다. (통신규약 3장)
///
/// 데이터소스는 `response.data` 를 바로 씁니다. 데이터소스마다 `_data` 를 만들지 않습니다.
/// 여기서는 공통 응답인지(`success == true`)만 보고, data 는 있는 그대로 넘깁니다.
/// 본문을 읽지 않는 수정·삭제는 data 가 어떤 값이어도 성공으로 끝나고,
/// data 를 읽는 쪽의 형식 오류는 Repository 가 응답 해석 실패로 바꿉니다.
/// 공통 응답이 아니면(success 가 true 가 아니거나 본문이 객체가 아님) badResponse 로 거절합니다.
/// 실패 응답(4xx·5xx)은 Dio 가 오류로 넘기므로 여기를 거치지 않고, 본문은 그대로 남습니다.
///
/// 토큰 재발급 뒤 다시 보낸 요청은 `AuthInterceptor` 가 `plainDio` 로 보내고 그 응답으로 끝내서(resolve)
/// 이 인터셉터를 다시 거치지 않습니다. 그래서 `plainDio` 에도 이 인터셉터를 붙입니다.
class ApiResponseInterceptor extends Interceptor {
  const ApiResponseInterceptor();

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final body = response.data;
    if (body is! Map || body['success'] != true) {
      handler.reject(response.badResponse());
      return;
    }
    handler.next(response..data = body['data']);
  }
}
