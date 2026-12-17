import 'package:moamoa/core/storage/jwt.dart';
import 'package:moamoa/core/usecases/usecase.dart';

import 'params/login_with_email_params.dart';

/// 이메일·비밀번호 로그인 (7-2). 성공하면 받은 토큰을 돌려줍니다. (저장은 하지 않습니다)
abstract class LoginWithEmail extends Usecase<Jwt, LoginWithEmailParams> {}
