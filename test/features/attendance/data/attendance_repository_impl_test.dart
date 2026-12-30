import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/constants/profile_color.dart';
import 'package:moamoa/core/domain/app_failure.dart';
import 'package:moamoa/core/network/api_response_interceptor.dart';
import 'package:moamoa/features/attendance/data/datasources/attendance_remote_data_source_impl.dart';
import 'package:moamoa/features/attendance/data/repositories/attendance_repository_impl.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_list_request.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_status.dart';
import 'package:moamoa/features/attendance/domain/entities/attendance_update_request.dart';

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
  late AttendanceRepositoryImpl repository;

  void respond(int statusCode, String body) {
    adapter = _StubAdapter(statusCode, body);
    repository = AttendanceRepositoryImpl(
      attendanceRemoteDataSource: AttendanceRemoteDataSourceImpl(
        dio: Dio()
          ..httpClientAdapter = adapter
          ..interceptors.add(const ApiResponseInterceptor()),
      ),
    );
  }

  const request = AttendanceListRequest(meetingId: 1, scheduleId: 20);

  group(AttendanceRepositoryImpl, () {
    test('출석 현황을 구성원 순서 그대로 Entity 로 바꾸고 미체크는 상태 없음이 된다', () async {
      respond(200, '''
        {"success": true, "error": null,
         "data": {"scheduleId": 20, "attendances": [
           {"memberId": 3, "userName": "김모아", "profileColor": "BLUE", "status": "PRESENT"},
           {"memberId": 5, "userName": "이모아", "profileColor": null, "status": "LATE"},
           {"memberId": 7, "userName": "박모아", "profileColor": "DARK", "status": "ABSENT"},
           {"memberId": 9, "userName": null, "profileColor": "GRAY", "status": "UNCHECKED"}]}}
      ''');

      final members = await repository.getAttendances(request);

      expect(adapter.request!.path, '/v1/meetings/1/schedules/20/attendances');
      expect([for (final m in members) m.memberId], [3, 5, 7, 9]);
      expect(
        [for (final m in members) m.status],
        [
          AttendanceStatus.present,
          AttendanceStatus.late,
          AttendanceStatus.absent,
          null,
        ],
      );
      expect(members[0].profileColor, ProfileColor.blue);
      expect(members[1].profileColor, ProfileColor.lightBlue);
    });

    test('모르는 출석 상태가 오면 UnexpectedFailure 예외가 발생한다', () async {
      respond(200, '''
        {"success": true, "error": null,
         "data": {"scheduleId": 20, "attendances": [
           {"memberId": 3, "status": "EARLY_LEAVE"}]}}
      ''');

      await expectLater(
        repository.getAttendances(request),
        throwsA(isA<UnexpectedFailure>()),
      );
    });

    test('구성원별 출석 상태를 서버 값으로 바꿔 PATCH 본문에 담는다', () async {
      respond(200, '''
        {"success": true, "error": null,
         "data": {"scheduleId": 20, "attendances": [
           {"memberId": 3, "status": "PRESENT"}, {"memberId": 5, "status": "LATE"},
           {"memberId": 7, "status": "ABSENT"}]}}
      ''');

      await repository.updateAttendances(
        AttendanceUpdateRequest(
          meetingId: 1,
          scheduleId: 20,
          statuses: const {
            3: AttendanceStatus.present,
            5: AttendanceStatus.late,
            7: AttendanceStatus.absent,
          },
        ),
      );

      expect(adapter.request!.method, 'PATCH');
      expect(adapter.request!.data, {
        'attendances': [
          {'memberId': 3, 'status': 'PRESENT'},
          {'memberId': 5, 'status': 'LATE'},
          {'memberId': 7, 'status': 'ABSENT'},
        ],
      });
    });

    test('관리자가 아니라 403 으로 거절되면 서버 문구를 담은 ForbiddenFailure 예외가 발생한다', () async {
      respond(403, '''
        {"success": false, "data": null,
         "error": {"code": "FORBIDDEN", "message": "관리자만 출석을 볼 수 있습니다."}}
      ''');

      await expectLater(
        repository.getAttendances(request),
        throwsA(
          isA<ForbiddenFailure>().having(
            (e) => e.message,
            'message',
            '관리자만 출석을 볼 수 있습니다.',
          ),
        ),
      );
    });
  });
}
