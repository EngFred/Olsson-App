import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:olsson_app/core/constants/api_constants.dart';
import 'package:olsson_app/core/utils/app_logger.dart';
import 'package:olsson_app/data/datasources/chat_remote_data_source.dart';
import 'package:olsson_app/data/repositories/chat_repository_impl.dart';
import 'package:olsson_app/domain/repositories/chat_repository.dart';
import 'package:olsson_app/domain/usecases/chat_usecases.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // External
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);

  final dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: ApiConstants.connectTimeoutSeconds),
      receiveTimeout: const Duration(seconds: ApiConstants.receiveTimeoutSeconds),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  // ── Logger Package HTTP Interceptor ───────────────────────────────────────
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        AppLogger.log.i('🌐 [HTTP REQUEST] ${options.method} ➔ ${options.baseUrl}${options.path}\nPayload: ${options.data}');
        return handler.next(options);
      },
      onResponse: (response, handler) {
        AppLogger.log.d('✅ [HTTP RESPONSE ${response.statusCode}] ➔ ${response.requestOptions.path}\nData: ${response.data}');
        return handler.next(response);
      },
      onError: (DioException error, handler) {
        AppLogger.log.e(
          '❌ [HTTP ERROR ${error.response?.statusCode}] ➔ ${error.requestOptions.baseUrl}${error.requestOptions.path}\n'
          'Response Body: ${error.response?.data}\n'
          'Error Message: ${error.message}\n'
          'Error Type: ${error.type}',
          error: error,
          stackTrace: error.stackTrace,
        );
        return handler.next(error);
      },
    ),
  );

  sl.registerLazySingleton<Dio>(() => dio);

  // Data Sources
  sl.registerLazySingleton<ChatRemoteDataSource>(
    () => ChatRemoteDataSourceImpl(dio: sl<Dio>()),
  );

  // Repositories
  sl.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(remoteDataSource: sl<ChatRemoteDataSource>()),
  );

  // Use Cases
  sl.registerLazySingleton(() => SendMessageUseCase(sl<ChatRepository>()));
  sl.registerLazySingleton(() => VerifySessionUseCase(sl<ChatRepository>()));
  sl.registerLazySingleton(() => RetryTurnUseCase(sl<ChatRepository>()));
  sl.registerLazySingleton(() => GetSessionsUseCase(sl<ChatRepository>()));
  sl.registerLazySingleton(() => GetSessionHistoryUseCase(sl<ChatRepository>()));
  sl.registerLazySingleton(() => DeleteSessionUseCase(sl<ChatRepository>()));
}
