import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/vote_repository.dart';
import '../../domain/usecases/create_vote.dart';
import '../viewmodels/vote_create_state.dart';
import '../viewmodels/vote_create_view_model.dart';

// Repository

/// TODO: API 연동 시 실제 API 를 호출하는 구현체로 교체합니다.
/// 그 전까지는 override 하지 않으면 읽을 수 없습니다. (테스트는 Fake 를 주입)
final voteRepositoryProvider = Provider<VoteRepository>(
  (ref) => throw UnimplementedError('API 연동 시 구현체를 연결합니다.'),
);

// UseCase

final createVoteProvider = Provider<CreateVote>(
  (ref) => CreateVoteImpl(voteRepository: ref.watch(voteRepositoryProvider)),
);

// ViewModel

/// 인자는 투표를 만들 모임의 id 입니다.
/// autoDispose: 화면을 닫으면 입력값과 이전 제출 결과가 남지 않게 초기화합니다.
final voteCreateProvider = NotifierProvider.autoDispose
    .family<VoteCreateViewModel, VoteCreateState, int>(
      (meetingId) => VoteCreateViewModel(meetingId: meetingId),
    );
