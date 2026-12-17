import 'package:equatable/equatable.dart';

import 'api_error_code.dart';

/// 기능별 예외가 함께 쓰는 공통 부모
///
/// 오류 종류([code])와 서버 안내 문구([message])는 여기서 관리합니다.
/// 각 예외는 이 클래스를 상속하고, 그 상황에만 필요한 값을 필드로 더한 뒤 [props] 에도 넣습니다.
/// (예: [ApiException] 은 검증 실패 항목 details 를 더합니다.)
///
/// 화면·ViewModel 은 [code] 로 분기하고, 보여줄 문구는 [userMessage] 를 씁니다.
abstract class AppException extends Equatable implements Exception {
  const AppException({required this.code, this.message});

  /// 오류 종류 (통신규약 5장 error.code + 앱에서 생기는 경우)
  final ApiErrorCode code;

  /// 서버가 보낸 안내 문구. 응답을 받지 못했거나 문구가 없으면 null 입니다.
  final String? message;

  /// 화면에 보여줄 안내 문구 (통신규약 5장 "사용자 문구")
  ///
  /// - 앱·서버 구현 오류로만 생기는 코드(JSON 파싱, 필수 값 누락, 405, 415, 500)는 서버 문구 대신 공통 문구
  /// - 그 밖에는 서버 문구, 없으면 코드별 기본 문구
  ///
  /// 더한 필드로 문구가 달라지는 예외(예: 검증 실패 항목)는 이 getter 를 재정의합니다.
  String get userMessage {
    if (code.usesCommonMessage) return code.defaultMessage;
    return message ?? code.defaultMessage;
  }

  @override
  List<Object?> get props => [code, message];

  /// 로그에 예외가 찍힐 때 code·message 등 필드 값이 보이게 합니다. (release 에서도)
  @override
  bool get stringify => true;
}
