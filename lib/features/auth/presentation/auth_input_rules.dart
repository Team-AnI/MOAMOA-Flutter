/// 회원·인증 입력값 규칙 (PRD 8.6)
///
/// UI 계층에서 서버에 요청하기 전에 확인합니다. 형식이 맞지 않으면 요청을 보내지 않고 화면이 바로 안내합니다.
/// UseCase 는 이 규칙을 모릅니다. 서버가 거절한 검증 오류만 UseCase 에서 돌아옵니다.
/// 회원가입·비밀번호 재설정에서 같은 비밀번호 규칙을 씁니다.
///
/// 맞는지는 `isValid…` 로, 안내 문구는 `invalid…Message` 로 따로 읽습니다.
/// 안내 문구는 입력이 맞지 않을 때 보여주는 것이라, 맞는지 알려면 반드시 `isValid…` 를 쓰세요.
extension AuthInputRulesX on String {
  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static final _hasLetter = RegExp('[A-Za-z]');
  static final _hasDigit = RegExp('[0-9]');

  // 영문·숫자와 공백을 뺀 ASCII 기호만 허용합니다.
  static final _allowedPassword = RegExp(r'^[!-~]+$');

  /// 이름이 비었거나(공백만 포함) 20자를 넘으면 그 이유, 맞으면 null 입니다. 바깥에서는 [isValidName] 을 씁니다.
  String? get _nameIssue {
    final name = trim();
    if (name.isEmpty) return '이름을 입력해주세요.';
    if (name.length > 20) return '이름은 20자까지 입력할 수 있어요.';
    return null;
  }

  /// 이메일이 비었거나 형식이 다르거나 255자를 넘으면 그 이유, 맞으면 null 입니다. 바깥에서는 [isValidEmail] 을 씁니다.
  String? get _emailIssue {
    final email = trim();
    if (email.isEmpty) return '이메일을 입력해주세요.';
    if (email.length > 255) return '이메일은 255자까지 입력할 수 있어요.';
    if (!_email.hasMatch(email)) return '올바른 이메일 형식이 아니에요.';
    return null;
  }

  /// 비밀번호가 규칙에 맞지 않으면 그 이유, 맞으면 null 입니다. 바깥에서는 [isValidPassword] 를 씁니다.
  String? get _passwordIssue {
    if (isEmpty) return '비밀번호를 입력해주세요.';
    if (!_allowedPassword.hasMatch(this)) return '영문, 숫자, 기호만 사용할 수 있어요.';
    if (length < 8 || length > 72) return '8~72자로 입력해주세요.';
    if (!_hasLetter.hasMatch(this) || !_hasDigit.hasMatch(this)) {
      return '영문과 숫자를 모두 포함해주세요.';
    }
    return null;
  }

  /// 이름이 비지 않았고 20자 이하인지 (앞뒤 공백은 빼고 봅니다)
  bool get isValidName => _nameIssue == null;

  /// 이름이 맞지 않을 때 보여줄 안내 문구
  String get invalidNameMessage => _nameIssue ?? '이름을 입력해주세요.';

  /// 이메일이 형식에 맞는지 (앞뒤 공백은 빼고 봅니다)
  bool get isValidEmail => _emailIssue == null;

  /// 이메일이 맞지 않을 때 보여줄 안내 문구
  String get invalidEmailMessage => _emailIssue ?? '올바른 이메일 형식이 아니에요.';

  /// 휴대폰 번호(선택)가 20자 이하인지. 비어 있어도 맞습니다. (앞뒤 공백은 빼고 봅니다)
  bool get isValidPhone => trim().length <= 20;

  /// 휴대폰 번호가 맞지 않을 때 보여줄 안내 문구
  String get invalidPhoneMessage => '휴대폰 번호는 20자까지 입력할 수 있어요.';

  /// 로그인 비밀번호를 입력했는지. 로그인은 가입 때 규칙과 관계없이 입력했는지만 봅니다.
  /// 맞는지는 서버가 판단합니다.
  bool get isValidLoginPassword => isNotEmpty;

  /// 로그인 비밀번호가 비었을 때 보여줄 안내 문구
  String get invalidLoginPasswordMessage => '비밀번호를 입력해주세요.';

  /// 비밀번호가 규칙(영문과 숫자 포함 8~72자, 영문·숫자·기호만)에 맞는지
  bool get isValidPassword => _passwordIssue == null;

  /// 비밀번호가 규칙에 맞지 않을 때 보여줄 안내 문구
  String get invalidPasswordMessage => _passwordIssue ?? '비밀번호 규칙에 맞지 않아요.';
}
