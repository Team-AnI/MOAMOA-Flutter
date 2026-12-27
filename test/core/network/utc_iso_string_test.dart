import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/core/network/utc_iso_string.dart';

void main() {
  group('utcIsoString', () {
    test('시차가 있는 일시를 넣으면 UTC ISO-8601 문자열로 바뀐다', () {
      expect(
        utcIsoString(DateTime.parse('2026-11-08T07:00:00+09:00')),
        '2026-11-07T22:00:00.000Z',
      );
    });

    test('기기 시간대 일시를 넣으면 같은 순간의 UTC 문자열로 바뀐다', () {
      final local = DateTime(2026, 11, 8, 7);

      final result = utcIsoString(local);

      expect(result, endsWith('Z'));
      expect(DateTime.parse(result), local.toUtc());
    });
  });

  group('utcIsoStringOrNull', () {
    test('null 을 넣으면 null 을 돌려준다', () {
      expect(utcIsoStringOrNull(null), isNull);
    });

    test('일시를 넣으면 utcIsoString 과 같은 문자열을 돌려준다', () {
      expect(
        utcIsoStringOrNull(DateTime.parse('2026-11-08T07:00:00+09:00')),
        '2026-11-07T22:00:00.000Z',
      );
    });
  });

  group('utcIsoStrings', () {
    test('여러 일시를 넣으면 순서대로 UTC 문자열 목록으로 바뀐다', () {
      expect(
        utcIsoStrings([
          DateTime.parse('2026-11-08T07:00:00+09:00'),
          DateTime.utc(2026, 11, 8, 1, 30),
        ]),
        ['2026-11-07T22:00:00.000Z', '2026-11-08T01:30:00.000Z'],
      );
    });
  });
}
