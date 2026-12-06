import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthLocalDataSource _localDataSource;

  AuthRepositoryImpl(this._localDataSource);

  @override
  Future<UserEntity> login(String email, String password) {
    return _localDataSource.login(email, password);
  }

  @override
  Future<UserEntity> signup({
    required String name,
    required String email,
    required String password,
  }) {
    return _localDataSource.signup(
      name: name,
      email: email,
      password: password,
    );
  }

  @override
  Future<UserEntity?> getCurrentUser() {
    return _localDataSource.getCurrentUser();
  }

  @override
  Future<void> logout() {
    return _localDataSource.logout();
  }

  @override
  Future<UserEntity?> recordScan({required bool isBoycotted}) {
    return _localDataSource.recordScan(isBoycotted: isBoycotted);
  }
}
