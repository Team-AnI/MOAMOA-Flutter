import 'package:dio/dio.dart';

import '../../../../core/network/api_response_x.dart';
import '../models/create_notice_request.dart';
import '../models/delete_notice_request.dart';
import '../models/fetch_notice_detail_request.dart';
import '../models/fetch_notices_request.dart';
import '../models/mark_notice_read_request.dart';
import '../models/notice_list_model.dart';
import '../models/notice_model.dart';
import '../models/fetch_notice_reads_request.dart';
import '../models/notice_reads_model.dart';
import '../models/update_notice_request.dart';
import 'notice_remote_data_source.dart';

/// 공지 API 를 Dio 로 호출합니다.
///
/// 공통 응답의 data 는 core 인터셉터가 꺼내 주므로 `response.data` 를 바로 씁니다.
/// 실패 응답은 Dio 가 던지는 DioException 을 그대로 Repository 로 전달합니다.
class NoticeRemoteDataSourceImpl implements NoticeRemoteDataSource {
  const NoticeRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  final Dio _dio;

  @override
  Future<NoticeListModel> fetchNotices(FetchNoticesRequest request) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/v1/meetings/${request.meetingId}/notices',
      queryParameters: request.toJson(),
    );
    return NoticeListModel.fromJson(response.data!);
  }

  @override
  Future<NoticeModel> fetchNoticeDetail(
    FetchNoticeDetailRequest request,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/v1/meetings/${request.meetingId}/notices/${request.noticeId}',
    );
    return NoticeModel.fromJson(response.data!);
  }

  @override
  Future<int> createNotice(CreateNoticeRequest request) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/v1/meetings/${request.meetingId}/notices',
      data: request.toJson(),
    );
    final noticeId = response.data!['noticeId'];
    if (noticeId is! int) throw response.badResponse();
    return noticeId;
  }

  @override
  Future<void> updateNotice(UpdateNoticeRequest request) async {
    await _dio.patch<Map<String, dynamic>>(
      '/v1/meetings/${request.meetingId}/notices/${request.noticeId}',
      data: request.toJson(),
    );
  }

  @override
  Future<void> deleteNotice(DeleteNoticeRequest request) async {
    await _dio.delete<Map<String, dynamic>>(
      '/v1/meetings/${request.meetingId}/notices/${request.noticeId}',
    );
  }

  @override
  Future<void> markNoticeRead(MarkNoticeReadRequest request) async {
    final meetingId = request.meetingId;
    final noticeId = request.noticeId;
    await _dio.put<Map<String, dynamic>>(
      '/v1/meetings/$meetingId/notices/$noticeId/reads/me',
    );
  }

  @override
  Future<NoticeReadsModel> fetchNoticeReads(
    FetchNoticeReadsRequest request,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/v1/meetings/${request.meetingId}/notices/${request.noticeId}/reads',
    );
    return NoticeReadsModel.fromJson(response.data!);
  }
}
