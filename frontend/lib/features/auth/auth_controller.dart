import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';

class AuthController {
  AuthController({required this.repository});

  final AuthRepository repository;

  Future<UserModel?> restoreSession() {
    return repository.restoreSession();
  }

  Future<UserModel> login({
    required String identifier,
    required String password,
  }) {
    return repository.login(identifier: identifier, password: password);
  }

  Future<UserModel> signup({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) {
    return repository.signup(
      fullName: fullName,
      email: email,
      phone: phone,
      password: password,
    );
  }

  Future<void> logout() {
    return repository.logout();
  }
}
