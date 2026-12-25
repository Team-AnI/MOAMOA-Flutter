import 'package:moamoa/core/domain/app_failure.dart';

/// 에러를 사용자에게 보여줄 메시지로 바꿉니다.
String noticeErrorMessage(Object? error) {
  if (error is AppFailure) return error.userMessage;
  return const AppFailure.unexpected().userMessage;
}

/// 서버가 NOT_FOUND 를 보냈는지 (삭제되었거나 존재하지 않음)
bool isNoticeNotFound(Object? error) => error is NotFoundFailure;
