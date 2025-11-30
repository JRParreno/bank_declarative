import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import '../core/constants/api_constants.dart';
import '../data/datasources/remote/product_remote_datasource.dart';
import '../data/repositories/product_repository.dart';
import '../data/datasources/remote/form_remote_datasource.dart';
import '../data/repositories/form_repository.dart';
import '../data/datasources/remote/lov_remote_datasource.dart';
import '../data/repositories/lov_repository.dart';

final getIt = GetIt.instance;

/// Initialize dependency injection for the entire application
void initServiceLocator() {
  // Initialize datasources
  initDatasources();

  // Initialize repositories
  initRepositories();

  // Initialize blocs
  initBloc(getIt);
}

/// Initialize datasources
void initDatasources() {
  // Dio instance for API calls
  getIt.registerLazySingleton<Dio>(() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        headers: {'Content-Type': 'application/json'},
      ),
    );
    return dio;
  });

  // Remote datasources
  getIt.registerLazySingleton<ProductRemoteDatasource>(
    () => ProductRemoteDatasourceImpl(getIt<Dio>()),
  );
  getIt.registerLazySingleton<FormRemoteDatasource>(
    () => FormRemoteDatasourceImpl(getIt<Dio>()),
  );
  getIt.registerLazySingleton<LovRemoteDatasource>(
    () => LovRemoteDatasourceImpl(getIt<Dio>()),
  );
}

/// Initialize repositories
void initRepositories() {
  getIt.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(getIt<ProductRemoteDatasource>()),
  );
  getIt.registerLazySingleton<FormRepository>(
    () => FormRepositoryImpl(getIt<FormRemoteDatasource>()),
  );
  getIt.registerLazySingleton<LovRepository>(
    () => LovRepositoryImpl(getIt<LovRemoteDatasource>()),
  );
}

/// Initialize BLoC dependencies
/// Always add new blocs at the bottom of this function
void initBloc(GetIt sl) {
  // Products bloc will be added here
  // Example:
  // sl.registerLazySingleton<ProductsBloc>(
  //   () => ProductsBloc(sl<ProductRepository>()),
  // );
}
