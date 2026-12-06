import '../../app/injection_container.dart';
import 'data/datasources/auth_local_data_source.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';
import 'presentation/providers/auth_provider.dart';

class AuthDi {
  void init() {
    // Data source
    di.registerLazySingleton<AuthLocalDataSource>(
      () => AuthLocalDataSourceImpl(di()),
    );

    // Repository
    di.registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(di()),
    );

    // Provider
    di.registerLazySingleton<AuthProvider>(
      () => AuthProvider(di()),
    );
  }
}
