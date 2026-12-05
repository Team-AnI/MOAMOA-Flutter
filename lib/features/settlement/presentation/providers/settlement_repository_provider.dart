import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_provider.dart';
import '../../data/datasources/settlement_remote_data_source.dart';
import '../../data/datasources/settlement_remote_data_source_impl.dart';
import '../../data/repositories/settlement_repository_impl.dart';
import '../../domain/repositories/settlement_repository.dart';

final settlementRemoteDataSourceProvider = Provider<SettlementRemoteDataSource>(
  (ref) => SettlementRemoteDataSourceImpl(dio: ref.watch(dioProvider)),
);

final settlementRepositoryProvider = Provider<SettlementRepository>(
  (ref) => SettlementRepositoryImpl(
    settlementRemoteDataSource: ref.watch(settlementRemoteDataSourceProvider),
  ),
);
