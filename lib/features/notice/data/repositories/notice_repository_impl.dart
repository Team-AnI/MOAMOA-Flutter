import 'package:dio/dio.dart';
import 'package:moamoa/core/domain/app_failure.dart';
import 'package:moamoa/core/network/dio_exception_mapper.dart';

import '../../domain/entities/notice.dart';
import '../../domain/entities/notice_list_result.dart';
import '../../domain/entities/notice_reads.dart';
import '../../domain/repositories/notice_repository.dart';
import '../datasources/notice_remote_data_source.dart';
import '../models/create_notice_request.dart';
import '../models/delete_notice_request.dart';
import '../models/fetch_notice_detail_request.dart';
import '../models/fetch_notices_request.dart';
import '../models/mark_notice_read_request.dart';
import '../models/notice_list_model.dart';
import '../models/notice_model.dart';
import '../models/update_notice_request.dart';

/// DataSource 의 응답을 Entity 로 바꾸고, DioException 과 응답 해석 실패를 AppFailure 로 바꿉니다.
class NoticeRepositoryImpl implements NoticeRepository {
  const NoticeRepositoryImpl({
    required NoticeRemoteDataSource noticeRemoteDataSource,
  }) : _noticeRemoteDataSource = noticeRemoteDataSource;

  final NoticeRemoteDataSource _noticeRemoteDataSource;

  @override
  Future<NoticeListResult> getNotices({
    required int meetingId,
    required int page,
    required int size,
  }) {
    return _guard(() async {
      final response = await _noticeRemoteDataSource.fetchNotices(
        FetchNoticesRequest(meetingId: meetingId, page: page, size: size),
      );
      return response.toEntity();
    });
  }

  @override
  Future<Notice> getNoticeDetail({
    required int meetingId,
    required int noticeId,
  }) {
    return _guard(() async {
      final response = await _noticeRemoteDataSource.fetchNoticeDetail(
        FetchNoticeDetailRequest(meetingId: meetingId, noticeId: noticeId),
      );
      return response.toEntity();
    });
  }

  @override
  Future<int> createNotice({
    required int meetingId,
    required String title,
    required String content,
  }) {
    return _guard(
      () => _noticeRemoteDataSource.createNotice(
        CreateNoticeRequest(
          meetingId: meetingId,
          title: title,
          content: content,
        ),
      ),
    );
  }

  @override
  Future<void> updateNotice({
    required int meetingId,
    required int noticeId,
    String? title,
    String? content,
  }) {
    return _guard(
      () => _noticeRemoteDataSource.updateNotice(
        UpdateNoticeRequest(
          meetingId: meetingId,
          noticeId: noticeId,
          title: title,
          content: content,
        ),
      ),
    );
  }

  @override
  Future<void> deleteNotice({required int meetingId, required int noticeId}) {
    return _guard(
      () => _noticeRemoteDataSource.deleteNotice(
        DeleteNoticeRequest(meetingId: meetingId, noticeId: noticeId),
      ),
    );
  }

  @override
  Future<void> markNoticeRead({required int meetingId, required int noticeId}) {
    return _guard(
      () => _noticeRemoteDataSource.markNoticeRead(
        MarkNoticeReadRequest(meetingId: meetingId, noticeId: noticeId),
      ),
    );
  }

  @override
  Future<NoticeReads> getNoticeReadsInfoById({
    required int meetingId,
    required int noticeId,
  }) {
    throw UnimplementedError('데이터 계층 PR 에서 구현합니다.');
  }

  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw e.toAppFailure();
    } on TypeError {
      // data 를 모델로 바꾸다 필드 타입이 다르거나 값이 없어 실패한 경우
      throw const AppFailure.unexpected();
    } on FormatException {
      // 날짜 등 값의 형식이 달라 모델로 바꾸지 못한 경우
      throw const AppFailure.unexpected();
    }
  }
}
