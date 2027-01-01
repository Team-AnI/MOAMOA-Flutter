import '../models/create_settlement_request.dart';

/// 정산 API의 요청·응답을 전달합니다. 실패는 Repository에서 변환합니다.
abstract interface class SettlementRemoteDataSource {
  /// 생성된 정산의 식별자를 반환합니다.
  Future<int> createSettlement(CreateSettlementRequest request);
}
