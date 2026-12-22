import '../domain/repositories/group_repository.dart';

/// 기능별 화면에서 도메인 실패를 사용자 안내로 바꿉니다.
String groupErrorMessage(Object error) {
  if (error is GroupFailure) {
    return switch (error.reason) {
      GroupFailureReason.invalidResponse => '서버 응답을 표시할 수 없습니다.',
      GroupFailureReason.invalidCode => '유효하지 않은 초대 코드입니다.',
      GroupFailureReason.notFound => '모임을 찾을 수 없습니다. 목록을 새로고침해주세요.',
      GroupFailureReason.unauthorized => '로그인이 필요합니다.',
      GroupFailureReason.validation => '입력 내용을 확인해주세요.',
      GroupFailureReason.alreadyJoined => '이미 참여 중인 모임입니다.',
      GroupFailureReason.forbidden => '모임 관리자 권한이 필요합니다.',
      GroupFailureReason.conflict ||
      GroupFailureReason.unavailable => '요청을 완료하지 못했습니다. 다시 시도해주세요.',
    };
  }
  return '요청을 완료하지 못했습니다. 다시 시도해주세요.';
}
