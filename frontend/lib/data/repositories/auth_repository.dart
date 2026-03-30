import '../../core/network/api_client.dart';
import '../../core/network/api_service.dart';
import '../../core/services/storage_service.dart';
import '../models/user_model.dart';

class AuthRepository {
  AuthRepository({
    required this.storageService,
    required this.apiService,
  });

  final StorageService storageService;
  final ApiService apiService;

  Future<UserModel?> restoreSession() {
    return storageService.getCurrentUser();
  }

  Future<UserModel> login({
    required String identifier,
    required String password,
  }) async {
    final response = await apiService.login({
      'identifier': identifier.trim(),
      'password': password,
    });

    final user = _userFromEnvelope(response);
    await storageService.saveCurrentUser(user);
    return user;
  }

  Future<UserModel> signup({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    final response = await apiService.register({
      'name': fullName.trim(),
      'email': email.trim(),
      'phone': phone.trim(),
      'password': password,
    });

    final user = _userFromEnvelope(response);
    await storageService.saveCurrentUser(user);
    return user;
  }

  Future<void> logout() {
    return storageService.clearCurrentUser();
  }

  UserModel _userFromEnvelope(Map<String, dynamic> response) {
    final data = response['data'];
    if (data is Map<String, dynamic>) {
      return UserModel.fromJson(data);
    }
    if (data is Map) {
      return UserModel.fromJson(data.cast<String, dynamic>());
    }
    throw ApiException(message: 'Invalid auth response.', statusCode: 500);
  }
}
