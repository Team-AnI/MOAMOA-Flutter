import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/vote/data/repositories/vote_repository_impl.dart';
import 'package:moamoa/features/vote/presentation/providers/vote_providers.dart';

void main() {
  test('서버를 호출하는 구현체를 투표 Repository 로 돌려준다', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(voteRepositoryProvider), isA<VoteRepositoryImpl>());
  });
}
