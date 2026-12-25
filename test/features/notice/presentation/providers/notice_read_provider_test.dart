import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/domain/app_failure.dart';
import 'package:moamoa/features/notice/domain/entities/notice_detail_request.dart';
import 'package:moamoa/features/notice/presentation/providers/notice_providers.dart';

import '../../fakes/fake_notice_repository.dart';

void main() {
  const request = NoticeDetailRequest(meetingId: 1, noticeId: 3);

  group('noticeReadProvider', () {
    late FakeNoticeRepository repository;
    late ProviderContainer container;

    setUp(() {
      repository = FakeNoticeRepository(notices: [buildNotice(3)]);
      container = ProviderContainer.test(
        overrides: [noticeRepositoryProvider.overrideWithValue(repository)],
        retry: (_, _) => null,
      );
    });

    test('해당 공지의 읽음 처리를 요청한다', () async {
      await container.read(noticeReadProvider(request).future);

      expect(repository.readNoticeIds, [3]);
    });

    test('구독하는 동안에는 읽음 처리를 다시 요청하지 않는다', () async {
      container.listen(noticeReadProvider(request), (_, _) {});
      await container.read(noticeReadProvider(request).future);
      await container.read(noticeReadProvider(request).future);

      expect(repository.readNoticeIds, [3]);
    });

    test('읽음 처리가 AppFailure 로 실패해도 오류 없이 끝난다', () async {
      repository.readError = const AppFailure.forbidden(
        message: '모임 구성원이 아닙니다.',
      );

      await container.read(noticeReadProvider(request).future);

      expect(container.read(noticeReadProvider(request)).hasError, isFalse);
    });

    test('읽음 처리가 공지 예외가 아닌 오류로 실패해도 오류 없이 끝난다', () async {
      repository.readError = const UnexpectedFailure();

      await container.read(noticeReadProvider(request).future);

      expect(container.read(noticeReadProvider(request)).hasError, isFalse);
    });
  });
}
