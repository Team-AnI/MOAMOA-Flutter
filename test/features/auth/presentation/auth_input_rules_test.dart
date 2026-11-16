import 'package:flutter_test/flutter_test.dart';
import 'package:moamoa/features/auth/presentation/auth_input_rules.dart';

void main() {
  group('이메일 규칙', () {
    test('이메일 형식이면 맞다고 판단한다', () {
      expect('moa@example.com'.isValidEmail, isTrue);
    });

    test('앞뒤 공백은 빼고 판단한다', () {
      expect('  moa@example.com '.isValidEmail, isTrue);
    });

    test('비어 있으면 맞지 않다고 판단하고 이메일을 입력하라고 안내한다', () {
      expect('  '.isValidEmail, isFalse);
      expect('  '.invalidEmailMessage, '이메일을 입력해주세요.');
    });

    test('256자면 맞지 않다고 판단하고 255자까지 입력할 수 있다고 안내한다', () {
      final email = '${'a' * 244}@example.com';

      expect(email.isValidEmail, isFalse);
      expect(email.invalidEmailMessage, '이메일은 255자까지 입력할 수 있어요.');
    });

    test('@ 나 도메인이 없으면 맞지 않다고 판단하고 형식이 다르다고 안내한다', () {
      for (final email in ['moa.example.com', 'moa@example']) {
        expect(email.isValidEmail, isFalse);
        expect(email.invalidEmailMessage, '올바른 이메일 형식이 아니에요.');
      }
    });
  });

  group('로그인 비밀번호 규칙', () {
    test('비밀번호를 입력했으면 가입 규칙과 관계없이 맞다고 판단한다', () {
      expect('1234'.isValidLoginPassword, isTrue);
    });

    test('비어 있으면 맞지 않다고 판단하고 비밀번호를 입력하라고 안내한다', () {
      expect(''.isValidLoginPassword, isFalse);
      expect(''.invalidLoginPasswordMessage, '비밀번호를 입력해주세요.');
    });
  });

  group('비밀번호 규칙', () {
    test('영문과 숫자를 포함한 8자면 맞다고 판단한다', () {
      expect('moamoa12'.isValidPassword, isTrue);
    });

    test('기호를 포함해도 맞다고 판단한다', () {
      expect('moa!@#12'.isValidPassword, isTrue);
    });

    test('72자까지 맞다고 판단한다', () {
      expect('${'a' * 71}1'.isValidPassword, isTrue);
    });

    test('비어 있으면 맞지 않다고 판단하고 입력하라고 안내한다', () {
      expect(''.isValidPassword, isFalse);
      expect(''.invalidPasswordMessage, '비밀번호를 입력해주세요.');
    });

    test('7자 이하이거나 73자 이상이면 맞지 않다고 판단하고 길이를 안내한다', () {
      for (final password in ['moamo12', '${'a' * 72}1']) {
        expect(password.isValidPassword, isFalse);
        expect(password.invalidPasswordMessage, '8~72자로 입력해주세요.');
      }
    });

    test('숫자나 영문이 빠지면 맞지 않다고 판단하고 둘 다 포함하라고 안내한다', () {
      for (final password in ['moamoamoa', '12345678']) {
        expect(password.isValidPassword, isFalse);
        expect(password.invalidPasswordMessage, '영문과 숫자를 모두 포함해주세요.');
      }
    });

    test('공백이나 한글이 있으면 맞지 않다고 판단하고 쓸 수 있는 글자를 안내한다', () {
      for (final password in ['moa moa12', '모아moa1234', ' moamoa12']) {
        expect(password.isValidPassword, isFalse);
        expect(password.invalidPasswordMessage, '영문, 숫자, 기호만 사용할 수 있어요.');
      }
    });
  });

  group('이름 규칙', () {
    test('이름이 있으면 맞다고 판단한다', () {
      expect('이서연'.isValidName, isTrue);
    });

    test('공백만 있으면 맞지 않다고 판단하고 이름을 입력하라고 안내한다', () {
      expect('   '.isValidName, isFalse);
      expect('   '.invalidNameMessage, '이름을 입력해주세요.');
    });

    test('앞뒤 공백을 빼고 20자면 맞다고 판단한다', () {
      expect(' ${'가' * 20} '.isValidName, isTrue);
    });

    test('21자면 맞지 않다고 판단하고 20자까지 입력할 수 있다고 안내한다', () {
      final name = '가' * 21;

      expect(name.isValidName, isFalse);
      expect(name.invalidNameMessage, '이름은 20자까지 입력할 수 있어요.');
    });
  });

  group('휴대폰 번호 규칙', () {
    test('비어 있으면 선택 입력이라 맞다고 판단한다', () {
      expect(''.isValidPhone, isTrue);
    });

    test('20자면 맞다고 판단한다', () {
      expect(('1' * 20).isValidPhone, isTrue);
    });

    test('21자면 맞지 않다고 판단하고 20자까지 입력할 수 있다고 안내한다', () {
      final phone = '1' * 21;

      expect(phone.isValidPhone, isFalse);
      expect(phone.invalidPhoneMessage, '휴대폰 번호는 20자까지 입력할 수 있어요.');
    });
  });
}
