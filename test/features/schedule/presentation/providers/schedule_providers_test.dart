import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/schedule/data/repositories/schedule_repository_impl.dart';
import 'package:moamoa/features/schedule/presentation/providers/schedule_providers.dart';

void main() {
  test('서버를 호출하는 구현체를 Repository 로 돌려준다', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(
      container.read(scheduleRepositoryProvider),
      isA<ScheduleRepositoryImpl>(),
    );
  });

  test('권한 정보가 연동되기 전에는 관리자가 아니다 (일정 만들기 버튼 숨김)', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(scheduleAdminProvider), isFalse);
  });
}
