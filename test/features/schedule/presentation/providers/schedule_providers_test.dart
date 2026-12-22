import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/schedule/data/repositories/schedule_repository_impl.dart';
import 'package:moamoa/features/schedule/presentation/providers/schedule_providers.dart';

void main() {
  group('scheduleRepositoryProvider', () {
    test('override 하지 않으면 서버를 호출하는 구현체를 돌려준다', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(
        container.read(scheduleRepositoryProvider),
        isA<ScheduleRepositoryImpl>(),
      );
    });
  });
}
