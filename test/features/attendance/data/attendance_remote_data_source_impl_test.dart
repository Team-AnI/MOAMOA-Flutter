import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/network/api_response_interceptor.dart';
import 'package:moamoa/features/attendance/data/datasources/attendance_remote_data_source_impl.dart';
import 'package:moamoa/features/attendance/data/models/attendance_update.dart';
import 'package:moamoa/features/attendance/data/models/attendance_update_status.dart';
import 'package:moamoa/features/attendance/data/models/update_attendances_request.dart';

/// 서버 대신 정해 둔 응답을 돌려주고, 받은 요청을 기록하는 Dio 어댑터
class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.statusCode, this.body);

  final int statusCode;
  final String body;
  RequestOptions? request;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    return ResponseBody.fromString(
      body,
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _StubAdapter adapter;
  late AttendanceRemoteDataSourceImpl dataSource;

  void respond(int statusCode, String body) {
    adapter = _StubAdapter(statusCode, body);
    dataSource = AttendanceRemoteDataSourceImpl(
      dio: Dio()
        ..httpClientAdapter = adapter
        ..interceptors.add(const ApiResponseInterceptor()),
    );
  }

  group('6-1 출석 처리', () {
    test('구성원별 출석 상태를 본문에 담아 일정 출석 경로로 PATCH 한다', () async {
      respond(200, '''
        {"success": true, "error": null,
         "data": {"scheduleId": 20, "attendances": [
           {"memberId": 3, "status": "PRESENT"},
           {"memberId": 5, "status": "LATE"},
           {"memberId": 7, "status": "ABSENT"}]}}
      ''');

      await dataSource.updateAttendances(
        UpdateAttendancesRequest(
          meetingId: 1,
          scheduleId: 20,
          attendances: const [
            AttendanceUpdate(
              memberId: 3,
              status: AttendanceUpdateStatus.present,
            ),
            AttendanceUpdate(memberId: 5, status: AttendanceUpdateStatus.late),
            AttendanceUpdate(
              memberId: 7,
              status: AttendanceUpdateStatus.absent,
            ),
          ],
        ),
      );

      expect(adapter.request!.method, 'PATCH');
      expect(adapter.request!.path, '/v1/meetings/1/schedules/20/attendances');
      expect(adapter.request!.data, {
        'attendances': [
          {'memberId': 3, 'status': 'PRESENT'},
          {'memberId': 5, 'status': 'LATE'},
          {'memberId': 7, 'status': 'ABSENT'},
        ],
      });
    });

    test('일정이 취소·투표 중이라 422 실패 응답이면 DioException 이 발생한다', () async {
      respond(422, '''
        {"success": false, "data": null,
         "error": {"code": "UNPROCESSABLE_ENTITY", "message": "출석을 처리할 수 없는 일정입니다."}}
      ''');

      await expectLater(
        dataSource.updateAttendances(
          UpdateAttendancesRequest(
            meetingId: 1,
            scheduleId: 20,
            attendances: const [
              AttendanceUpdate(
                memberId: 3,
                status: AttendanceUpdateStatus.present,
              ),
            ],
          ),
        ),
        throwsA(isA<DioException>()),
      );
    });

    test('출석을 하나도 담지 않으면 AssertionError 가 발생한다', () {
      expect(
        () => UpdateAttendancesRequest(
          meetingId: 1,
          scheduleId: 20,
          attendances: const [],
        ),
        throwsA(isA<AssertionError>()),
      );
    });

    test('같은 구성원을 두 번 담으면 AssertionError 가 발생한다', () {
      expect(
        () => UpdateAttendancesRequest(
          meetingId: 1,
          scheduleId: 20,
          attendances: const [
            AttendanceUpdate(
              memberId: 3,
              status: AttendanceUpdateStatus.present,
            ),
            AttendanceUpdate(memberId: 3, status: AttendanceUpdateStatus.late),
          ],
        ),
        throwsA(isA<AssertionError>()),
      );
    });
  });
}
