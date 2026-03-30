import '../../core/services/storage_service.dart';
import '../models/user_model.dart';

class AuthRepository {
  AuthRepository({required this.storageService});

  final StorageService storageService;

  Future<UserModel?> restoreSession() {
    return storageService.getCurrentUser();
  }

  Future<UserModel> login({
    required String identifier,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));

    final sanitized = identifier.trim();
    final isEmail = sanitized.contains('@');
    final cleanPhone = sanitized.replaceAll(RegExp(r'\D'), '');
    final user = UserModel(
      id: 'user-${DateTime.now().microsecondsSinceEpoch}',
      fullName: isEmail ? _displayNameFromEmail(sanitized) : 'Suraksha Member',
      email: isEmail ? sanitized : '',
      phone: isEmail ? '+91 9999999999' : cleanPhone,
    );

    await storageService.saveCurrentUser(user);
    return user;
  }

  Future<UserModel> signup({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 550));

    final user = UserModel(
      id: 'user-${DateTime.now().microsecondsSinceEpoch}',
      fullName: fullName.trim(),
      email: email.trim(),
      phone: phone.trim(),
    );

    await storageService.saveCurrentUser(user);
    return user;
  }

  Future<void> logout() {
    return storageService.clearCurrentUser();
  }

  String _displayNameFromEmail(String email) {
    final raw = email.split('@').first.replaceAll(RegExp(r'[._-]'), ' ').trim();
    if (raw.isEmpty) {
      return 'Suraksha Member';
    }
    return raw
        .split(' ')
        .where((part) => part.isNotEmpty)
        .map(
          (part) =>
              '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}',
        )
        .join(' ');
  }
}
