import '../models/jwt_model.dart';
import '../models/login_request.dart';

abstract interface class AuthRemoteDataSource {
  /// POST /v1/auth/login
  Future<JwtModel> login(LoginRequest request);
}
