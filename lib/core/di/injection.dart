import 'package:get_it/get_it.dart';

import '../../features/authentication/data/auth_repository_impl.dart';
import '../../features/authentication/domain/auth_repository.dart';
import '../../features/authentication/presentation/bloc/auth_bloc.dart';
import '../../features/export/data/csv_service.dart';
import '../../features/feedback_flow/feedback_flow_cubit.dart';
import '../../features/feedback_history/data/repositories/feedback_repository_impl.dart';
import '../../features/feedback_history/data/repositories/user_details_repository_impl.dart';
import '../../features/feedback_history/domain/repositories/feedback_repository.dart';
import '../../features/feedback_history/domain/repositories/user_details_repository.dart';
import '../../services/database/database_service.dart';
import '../../services/device/biometric_service.dart';
import '../../services/device/device_info_service.dart';
import '../../services/storage/export_storage_service.dart';
import '../../services/storage/media_storage_service.dart';

final getIt = GetIt.instance;

/// Registers every dependency. Opens the database first; throws
/// [DatabaseException] if that fails so the app can show a retry screen.
Future<void> configureDependencies({String? hivePath}) async {
  await getIt.reset();

  final db = DatabaseService();
  await db.init(path: hivePath);

  getIt
    // Services
    ..registerSingleton<DatabaseService>(db)
    ..registerLazySingleton(DeviceInfoService.new)
    ..registerLazySingleton(MediaStorageService.new)
    ..registerLazySingleton(BiometricService.new)
    ..registerLazySingleton(ExportStorageService.new)
    ..registerLazySingleton(CsvService.new)
    // Repositories
    ..registerLazySingleton<AuthRepository>(
        () => AuthRepositoryImpl(getIt<DatabaseService>()))
    ..registerLazySingleton<FeedbackRepository>(
        () => FeedbackRepositoryImpl(getIt<DatabaseService>()))
    ..registerLazySingleton<UserDetailsRepository>(
        () => UserDetailsRepositoryImpl(getIt<DatabaseService>()))
    // App-wide state (screen-level blocs are created by their pages)
    ..registerLazySingleton(() => AuthBloc(getIt<AuthRepository>()))
    ..registerLazySingleton(FeedbackFlowCubit.new);
}
