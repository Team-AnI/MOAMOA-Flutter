import 'package:freezed_annotation/freezed_annotation.dart';

import 'api_field_error.dart';

part 'app_failure.freezed.dart';

/// 서버 요청이 실패한 이유 (통신규약 3·5장)
///
/// 도메인에서 쓰는 실패 타입이라 Dio 를 모릅니다. data 계층(Repository 구현체)이
/// `core/network` 의 `toAppFailure()` 로 `DioException` 을 바꿔 던집니다.
/// 통신규약의 error.code 는 기능과 상관없이 고정이라, 기능별 예외 없이 이 타입 하나를 씁니다.
/// 화면·ViewModel 은 종류(예: [NotFoundFailure])로 분기하고, 보여줄 문구는 `userMessage` 를 씁니다.
@freezed
sealed class AppFailure with _$AppFailure implements Exception {
  /// 400 VALIDATION_ERROR·INPUT_ERROR. 입력 항목별 이유([details])는 VALIDATION_ERROR 에만 있습니다.
  const factory AppFailure.validation({
    String? message,
    @Default(<ApiFieldError>[]) List<ApiFieldError> details,
  }) = ValidationFailure;

  /// 401 UNAUTHORIZED. 토큰 재발급은 인터셉터가 처리하고, 로그인 실패일 때만 화면에 문구를 보여줍니다.
  const factory AppFailure.unauthorized({String? message}) =
      UnauthorizedFailure;

  /// 403 FORBIDDEN. 모임 구성원이 아니거나 관리자가 아닙니다.
  const factory AppFailure.forbidden({String? message}) = ForbiddenFailure;

  /// 404 NOT_FOUND.
  const factory AppFailure.notFound({String? message}) = NotFoundFailure;

  /// 409 CONFLICT. 중복·동시 처리 충돌입니다.
  const factory AppFailure.conflict({String? message}) = ConflictFailure;

  /// 422 UNPROCESSABLE_ENTITY. 형식은 맞지만 지금 상태에서 처리할 수 없습니다.
  const factory AppFailure.unprocessable({String? message}) =
      UnprocessableFailure;

  /// 정상 사용 중에는 나오지 않는 실패라 서버 문구 대신 공통 문구를 보여줍니다. (통신규약 5장)
  ///
  /// JSON_PARSE_ERROR·MISSING_REQUIRED_VALUE·METHOD_NOT_ALLOWED·UNSUPPORTED_MEDIA_TYPE·INTERNAL_ERROR,
  /// 명세에 없는 code, 응답을 받지 못함(연결 실패·시간 초과), 응답 본문을 해석하지 못함.
  const factory AppFailure.unexpected() = UnexpectedFailure;
}

/// 화면에 보여줄 안내 문구 (통신규약 5장 "사용자 문구")
extension AppFailureMessageX on AppFailure {
  static const commonMessage = '일시적인 오류가 발생했습니다. 잠시 후 다시 시도해 주세요.';

  /// - 검증 실패는 비어 있지 않은 첫 항목의 이유, 없으면 서버 문구
  /// - 그 밖에는 서버 문구
  /// - 서버 문구가 없거나 [UnexpectedFailure] 이면 공통 문구
  String get userMessage => switch (this) {
    ValidationFailure(:final details, :final message) =>
      details
          .map((d) => d.reason)
          .firstWhere(
            (reason) => reason.trim().isNotEmpty,
            orElse: () => message ?? commonMessage,
          ),
    UnauthorizedFailure(:final message) ||
    ForbiddenFailure(:final message) ||
    NotFoundFailure(:final message) ||
    ConflictFailure(:final message) ||
    UnprocessableFailure(:final message) => message ?? commonMessage,
    UnexpectedFailure() => commonMessage,
  };
}

/// 입력 칸 아래 문구용
extension ValidationFailureX on ValidationFailure {
  /// [field] 입력 항목의 검증 실패 이유. 없으면 null 입니다.
  String? reasonFor(String field) {
    for (final detail in details) {
      if (detail.field == field) return detail.reason;
    }
    return null;
  }
}
