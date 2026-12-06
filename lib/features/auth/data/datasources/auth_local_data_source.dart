import 'dart:convert';
import '../../../../core/services/local storage/local_storage_service.dart';
import '../models/user_model.dart';

abstract class AuthLocalDataSource {
  Future<UserModel> login(String email, String password);
  Future<UserModel> signup({
    required String name,
    required String email,
    required String password,
  });
  Future<UserModel?> getCurrentUser();
  Future<void> logout();
  Future<UserModel?> recordScan({required bool isBoycotted});
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final LocalStorageService _storageService;

  static const String _usersDbKey = 'scaneth_users_db';
  static const String _currentUserEmailKey = 'scaneth_current_user_email';

  AuthLocalDataSourceImpl(this._storageService);

  Future<Map<String, dynamic>> _loadUsersDb() async {
    try {
      final raw = await _storageService.readValue(_usersDbKey);
      if (raw != null && raw is String && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          return Map<String, dynamic>.from(decoded);
        }
      }
    } catch (_) {}
    return {};
  }

  Future<void> _saveUsersDb(Map<String, dynamic> db) async {
    await _storageService.setValue(_usersDbKey, jsonEncode(db));
  }

  @override
  Future<UserModel> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final db = await _loadUsersDb();

    if (db.containsKey(normalizedEmail)) {
      throw Exception('An account with this email already exists.');
    }

    final user = UserModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name.trim(),
      email: normalizedEmail,
      createdAt: DateTime.now(),
      totalScans: 0,
      boycottsAvoided: 0,
    );

    final record = user.toJson()..['password'] = password;
    db[normalizedEmail] = record;

    await _saveUsersDb(db);
    await _storageService.setValue(_currentUserEmailKey, normalizedEmail);

    return user;
  }

  @override
  Future<UserModel> login(String email, String password) async {
    final normalizedEmail = email.trim().toLowerCase();
    final db = await _loadUsersDb();

    if (!db.containsKey(normalizedEmail)) {
      throw Exception('No account found for this email.');
    }

    final record = Map<String, dynamic>.from(db[normalizedEmail] as Map);
    if (record['password'] != password) {
      throw Exception('Incorrect password. Please try again.');
    }

    await _storageService.setValue(_currentUserEmailKey, normalizedEmail);
    return UserModel.fromJson(record);
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final email = await _storageService.readValue(_currentUserEmailKey);
    if (email == null || email is! String || email.isEmpty) {
      return null;
    }

    final db = await _loadUsersDb();
    if (!db.containsKey(email)) {
      return null;
    }

    final record = Map<String, dynamic>.from(db[email] as Map);
    return UserModel.fromJson(record);
  }

  @override
  Future<void> logout() async {
    await _storageService.deleteValue(_currentUserEmailKey);
  }

  @override
  Future<UserModel?> recordScan({required bool isBoycotted}) async {
    final email = await _storageService.readValue(_currentUserEmailKey);
    if (email == null || email is! String || email.isEmpty) {
      return null;
    }

    final db = await _loadUsersDb();
    if (!db.containsKey(email)) {
      return null;
    }

    final record = Map<String, dynamic>.from(db[email] as Map);
    final currentScans = (record['totalScans'] as num?)?.toInt() ?? 0;
    final currentBoycotts = (record['boycottsAvoided'] as num?)?.toInt() ?? 0;

    record['totalScans'] = currentScans + 1;
    if (isBoycotted) {
      record['boycottsAvoided'] = currentBoycotts + 1;
    }

    db[email] = record;
    await _saveUsersDb(db);

    return UserModel.fromJson(record);
  }
}
