import 'dart:async';

import 'package:moamoa/features/notice/domain/entities/notice.dart';
import 'package:moamoa/features/notice/domain/entities/notice_author.dart';
import 'package:moamoa/core/errors/api_error_code.dart';
import 'package:moamoa/core/errors/api_exception.dart';
import 'package:moamoa/features/notice/domain/entities/notice_list_result.dart';
import 'package:moamoa/features/notice/domain/entities/notice_reads.dart';
import 'package:moamoa/features/notice/domain/repositories/notice_repository.dart';

/// 테스트용 공지 생성 헬퍼
Notice buildNotice(
  int id, {
  String? title,
  String? content,
  NoticeAuthor? author,
  int? readCount,
  int? totalCount,
}) {
  return Notice(
    id: id,
    title: title ?? '공지 $id',
    content: content,
    createdAt: DateTime(2026, 10, 1).add(Duration(days: id)),
    author: author,
    readCount: readCount,
    totalCount: totalCount,
  );
}

/// 메모리에 공지를 저장하는 테스트용 Repository
class FakeNoticeRepository implements NoticeRepository {
  FakeNoticeRepository({List<Notice>? notices}) : notices = [...?notices];

  /// 저장된 공지 (최신순)
  final List<Notice> notices;

  /// 값이 있으면 모든 호출이 이 예외를 던집니다.
  ApiException? error;

  /// getNotices 호출 횟수
  int getNoticesCallCount = 0;

  /// 페이지별로 응답을 붙잡아 두는 장치. 넣어 둔 Completer 를 complete 해야 응답합니다.
  /// (요청 완료 순서가 뒤바뀌는 상황을 재현할 때 사용)
  final Map<int, Completer<void>> pageGates = {};

  /// 페이지별로 응답 대신 던질 예외. 붙잡아 둔 응답([pageGates])을 풀 때 던집니다.
  final Map<int, NoticeException> pageErrors = {};

  /// 값이 있으면 getNoticeDetail 응답을 complete 될 때까지 붙잡아 둡니다.
  Completer<void>? detailGate;

  /// 값이 있으면 createNotice 응답을 complete 될 때까지 붙잡아 둡니다.
  Completer<void>? createGate;

  /// 값이 있으면 deleteNotice 응답을 complete 될 때까지 붙잡아 둡니다.
  Completer<void>? deleteGate;

  /// markNoticeRead 로 읽음 처리를 요청한 공지 ID (호출 순서대로)
  final List<int> readNoticeIds = [];

  /// 값이 있으면 markNoticeRead 만 이 예외를 던집니다. (상세 조회는 성공하고 읽음만 실패하는 상황)
  Exception? readError;

  /// getNoticeReadsInfoById 가 돌려줄 공지별 읽음 현황. 없으면 아무도 읽지 않은 현황을 돌려줍니다.
  final Map<int, NoticeReads> readsByNoticeId = {};

  /// 값이 있으면 getNoticeReadsInfoById 만 이 예외를 던집니다. (상세는 보이고 읽음 현황만 실패하는 상황)
  Exception? readsError;

  /// 값이 있으면 getNoticeReadsInfoById 응답을 complete 될 때까지 붙잡아 둡니다.
  Completer<void>? readsGate;

  /// getNoticeReadsInfoById 를 요청한 때마다, 그 순간까지 읽음 처리를 요청한 공지 ID
  final List<List<int>> readNoticeIdsAtReadsRequest = [];

  int _nextId = 1000;

  void _throwIfError() {
    if (error != null) throw error!;
  }

  int _indexOf(int noticeId) {
    final index = notices.indexWhere((notice) => notice.id == noticeId);
    if (index < 0) {
      throw const ApiException(
        code: ApiErrorCode.notFound,
        message: '공지를 찾을 수 없습니다.',
      );
    }
    return index;
  }

  @override
  Future<NoticeListResult> getNotices({
    required int meetingId,
    required int page,
    required int size,
  }) async {
    getNoticesCallCount++;
    _throwIfError();
    // 요청한 시점의 데이터로 응답을 만들고, 붙잡아 둔 경우 나중에 돌려줍니다.
    final start = (page * size).clamp(0, notices.length);
    final end = (start + size).clamp(0, notices.length);
    final result = NoticeListResult(
      notices: notices.sublist(start, end),
      page: page,
      size: size,
      hasNext: end < notices.length,
    );
    await pageGates[page]?.future;
    final pageError = pageErrors[page];
    if (pageError != null) throw pageError;
    return result;
  }

  @override
  Future<Notice> getNoticeDetail({
    required int meetingId,
    required int noticeId,
  }) async {
    await detailGate?.future;
    _throwIfError();
    return notices[_indexOf(noticeId)];
  }

  @override
  Future<int> createNotice({
    required int meetingId,
    required String title,
    required String content,
  }) async {
    _throwIfError();
    await createGate?.future;
    // 응답을 기다리는 사이 실패하도록 바뀐 경우 (등록 중 실패 상황 재현)
    _throwIfError();
    final id = _nextId++;
    notices.insert(
      0,
      Notice(id: id, title: title, content: content, createdAt: DateTime.now()),
    );
    return id;
  }

  @override
  Future<void> updateNotice({
    required int meetingId,
    required int noticeId,
    String? title,
    String? content,
  }) async {
    _throwIfError();
    final index = _indexOf(noticeId);
    final old = notices[index];
    // 작성자·작성 시각은 수정해도 그대로입니다.
    notices[index] = old.copyWith(
      title: title ?? old.title,
      content: content ?? old.content,
    );
  }

  @override
  Future<void> deleteNotice({
    required int meetingId,
    required int noticeId,
  }) async {
    await deleteGate?.future;
    _throwIfError();
    notices.removeAt(_indexOf(noticeId));
  }

  @override
  Future<void> markNoticeRead({
    required int meetingId,
    required int noticeId,
  }) async {
    readNoticeIds.add(noticeId);
    if (readError != null) throw readError!;
  }

  @override
  Future<NoticeReads> getNoticeReadsInfoById({
    required int meetingId,
    required int noticeId,
  }) async {
    _throwIfError();
    readNoticeIdsAtReadsRequest.add([...readNoticeIds]);
    // 요청한 시점의 현황으로 응답을 만들고, 붙잡아 둔 경우 나중에 돌려줍니다.
    final snapshot =
        readsByNoticeId[noticeId] ??
        const NoticeReads(
          readCount: 0,
          totalCount: 0,
          readMembers: [],
          unreadMembers: [],
        );
    await readsGate?.future;
    if (readsError != null) throw readsError!;
    _indexOf(noticeId);
    return snapshot;
  }
}
