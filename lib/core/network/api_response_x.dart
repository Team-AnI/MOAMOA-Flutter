import 'package:dio/dio.dart';

/// 공통 응답 { success, data, error, timestamp } 를 읽는 확장 (통신규약 3장)
///
/// 데이터소스는 응답에서 data 를 꺼낼 때 이 확장을 씁니다. 데이터소스마다 `_data` 를 따로 만들지 않습니다.
/// 응답 형식이 다르면 크래시 대신 [DioException] 을 던져 Repository 에서 처리되게 합니다.
extension ApiResponseX on Response<Map<String, dynamic>> {
  /// 공통 응답의 data 객체. 객체가 아니면(없거나 목록·문자열 등) [badResponse] 를 던집니다.
  Map<String, dynamic> get apiData {
    final data = this.data?['data'];
    if (data is! Map<String, dynamic>) throw badResponse();
    return data;
  }

  /// 응답 형식이 기대와 다를 때 던질 예외. data 안의 값이 다를 때(예: id 가 정수가 아님)도 씁니다.
  DioException badResponse() => DioException.badResponse(
    statusCode: statusCode ?? 200,
    requestOptions: requestOptions,
    response: this,
  );
}
