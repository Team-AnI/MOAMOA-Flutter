import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moamoa/core/network/dio_provider.dart';
import 'package:moamoa/features/vote/data/datasources/vote_remote_data_source.dart';
import 'package:moamoa/features/vote/data/datasources/vote_remote_data_source_impl.dart';
import 'package:moamoa/features/vote/data/repositories/vote_repository_impl.dart';
import 'package:moamoa/features/vote/domain/repositories/vote_repository.dart';
import 'package:moamoa/features/vote/domain/usecases/create_vote.dart';
import 'package:moamoa/features/vote/presentation/viewmodels/vote_create_state.dart';
import 'package:moamoa/features/vote/presentation/viewmodels/vote_create_view_model.dart';

final voteRemoteDataSourceProvider = Provider<VoteRemoteDataSource>(
  (ref) => VoteRemoteDataSourceImpl(dio: ref.watch(dioProvider)),
);

final voteRepositoryProvider = Provider<VoteRepository>(
  (ref) => VoteRepositoryImpl(
    voteRemoteDataSource: ref.watch(voteRemoteDataSourceProvider),
  ),
);

final createVoteProvider = Provider<CreateVote>(
  (ref) => CreateVoteImpl(voteRepository: ref.watch(voteRepositoryProvider)),
);

/// 인자는 투표를 만들 모임의 id 입니다.
/// autoDispose: 화면을 닫으면 입력값과 이전 제출 결과가 남지 않게 초기화합니다.
final voteCreateProvider = NotifierProvider.autoDispose
    .family<VoteCreateViewModel, VoteCreateState, int>(
      (meetingId) => VoteCreateViewModel(meetingId: meetingId),
    );
