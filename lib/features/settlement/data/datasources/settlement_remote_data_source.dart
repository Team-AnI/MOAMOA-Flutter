import '../models/create_settlement_request.dart';
import '../models/created_settlement_model.dart';

/// 정산 API의 요청·응답을 전달합니다. 실패는 Repository에서 변환합니다.
abstract interface class SettlementRemoteDataSource {
  Future<CreatedSettlementModel> createSettlement(
    CreateSettlementRequest request,
  );
}
