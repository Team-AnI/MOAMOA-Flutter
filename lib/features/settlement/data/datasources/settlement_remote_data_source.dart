import '../models/settlement_create_model.dart';
import '../models/settlement_create_request.dart';
import '../models/settlement_detail_api_request.dart';
import '../models/settlement_detail_model.dart';
import '../models/settlement_list_model.dart';
import '../models/settlement_list_request.dart';
import '../models/settlement_response_model.dart';

abstract interface class SettlementRemoteDataSource {
  Future<SettlementResponseModel<SettlementCreateModel>> createSettlement(
    SettlementCreateRequest request,
  );
  Future<SettlementResponseModel<SettlementListModel>> getSettlements(
    SettlementListRequest request,
  );
  Future<SettlementResponseModel<SettlementDetailModel>> getSettlement(
    SettlementDetailApiRequest request,
  );
}
