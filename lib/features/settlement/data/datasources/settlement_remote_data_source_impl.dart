import 'package:dio/dio.dart';

import '../../../../core/network/api_response_x.dart';
import '../models/create_settlement_request.dart';
import '../models/created_settlement_model.dart';
import 'settlement_remote_data_source.dart';

/// 공통 Dio가 꺼낸 data를 읽으며, HTTP 실패를 그대로 전달합니다.
class SettlementRemoteDataSourceImpl implements SettlementRemoteDataSource {
  const SettlementRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  final Dio _dio;

  @override
  Future<CreatedSettlementModel> createSettlement(
    CreateSettlementRequest request,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/v1/meetings/${request.meetingId}/settlements',
      data: request.toJson(),
    );
    final data = response.data;
    if (data == null ||
        data['settlementId'] is! int ||
        data['title'] is! String ||
        data['totalAmount'] is! int ||
        data['memberCount'] is! int ||
        data['status'] is! String ||
        (data['noticeId'] != null && data['noticeId'] is! int)) {
      throw response.badResponse();
    }
    return CreatedSettlementModel.fromJson(data);
  }
}
