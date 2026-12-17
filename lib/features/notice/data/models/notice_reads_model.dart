import 'package:freezed_annotation/freezed_annotation.dart';

import 'notice_read_member_model.dart';

part 'notice_reads_model.freezed.dart';
part 'notice_reads_model.g.dart';

/// 공지 읽음 현황 응답 모델 (3-7)
@freezed
abstract class NoticeReadsModel with _$NoticeReadsModel {
  const factory NoticeReadsModel({
    required int readCount,
    required int totalCount,
    required List<NoticeReadMemberModel> readMembers,
    required List<NoticeReadMemberModel> unreadMembers,
  }) = _NoticeReadsModel;

  factory NoticeReadsModel.fromJson(Map<String, dynamic> json) =>
      _$NoticeReadsModelFromJson(json);
}
