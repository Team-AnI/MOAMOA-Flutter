import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

class SettlementHttpTestAdapter implements HttpClientAdapter {
  SettlementHttpTestAdapter(this.envelope);
  Map<String, dynamic> envelope;
  int statusCode = 200;
  final requests = <RequestOptions>[];
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode(envelope),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
