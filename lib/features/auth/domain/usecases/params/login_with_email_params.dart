import 'package:moamoa/core/usecases/params.dart';

final class LoginWithEmailParams extends Params {
  const LoginWithEmailParams({required this.email, required this.password});

  final String email;
  final String password;

  @override
  List<Object?> get props => [email, password];

  @override
  String toString() => 'LoginWithEmailParams(email: $email, password: ***)';
}
