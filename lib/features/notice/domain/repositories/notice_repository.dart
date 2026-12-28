import 'package:moamoa/core/domain/app_failure.dart';

import '../entities/notice.dart';
import '../entities/notice_list_result.dart';
import '../entities/notice_reads.dart';

/// 공지 Repository
///
/// 실패하면 [AppFailure] 를 던집니다.
abstract interface class NoticeRepository {
  /// 3-2 공지 목록 (최신순, 페이지 단위)
  Future<NoticeListResult> getNotices({
    required int meetingId,
    required int page,
    required int size,
  });

  /// 3-3 공지 상세
  Future<Notice> getNoticeDetail({
    required int meetingId,
    required int noticeId,
  });

  /// 3-1 공지 작성. 생성된 noticeId 를 반환합니다.
  Future<int> createNotice({
    required int meetingId,
    required String title,
    required String content,
  });

  /// 3-4 공지 수정. 보낸 필드만 변경됩니다.
  Future<void> updateNotice({
    required int meetingId,
    required int noticeId,
    String? title,
    String? content,
  });

  /// 3-5 공지 삭제
  Future<void> deleteNotice({required int meetingId, required int noticeId});

  /// 3-6 공지 읽음 처리. 여러 번 호출해도 처음 읽은 시각이 유지됩니다.
  Future<void> markNoticeRead({required int meetingId, required int noticeId});

  /// 3-7 공지 읽음 현황. 읽은 구성원과 읽지 않은 구성원을 함께 돌려줍니다.
  Future<NoticeReads> getNoticeReadsInfoById({
    required int meetingId,
    required int noticeId,
  });
}
