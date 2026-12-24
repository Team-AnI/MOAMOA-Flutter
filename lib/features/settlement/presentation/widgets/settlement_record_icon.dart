/// 목록에 표시할 그림입니다. 서버 값의 분류는 이 위젯을 사용하는 쪽에서 합니다.
enum SettlementRecordIcon {
  receipt('settlement_receipt'),
  calendar('settlement_calendar_check'),
  tent('settlement_tent');

  const SettlementRecordIcon(this._assetName);

  final String _assetName;

  String get assetPath => 'assets/group/$_assetName.svg';
}
