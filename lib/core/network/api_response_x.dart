import 'package:dio/dio.dart';

/// 응답 형식이 기대와 다를 때 던질 예외를 만드는 확장
extension ApiResponseX on Response<dynamic> {
  /// 응답 형식이 기대와 다를 때 던질 예외. data 안의 값이 다를 때(예: id 가 정수가 아님)도 씁니다.
  DioException badResponse() => DioException.badResponse(
    statusCode: statusCode ?? 200,
    requestOptions: requestOptions,
    response: this,
  );
}
