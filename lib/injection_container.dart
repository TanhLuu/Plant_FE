import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import 'core/network/api_client.dart';
import 'features/auth/data/datasources/auth_local_datasource.dart';
import 'features/auth/data/datasources/auth_remote_datasource.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/domain/usecases/login_usecase.dart';
import 'features/auth/domain/usecases/register_usecase.dart';
import 'features/auth/domain/usecases/logout_usecase.dart';
import 'features/auth/domain/usecases/get_current_user_usecase.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/plants/data/datasources/plant_remote_datasource.dart';
import 'features/plants/data/repositories/plant_repository_impl.dart';
import 'features/plants/domain/repositories/plant_repository.dart';
import 'features/plants/domain/usecases/plant_usecases.dart';
import 'features/plants/presentation/bloc/plant_bloc.dart';
import 'features/care/data/datasources/care_remote_datasource.dart';
import 'features/care/data/repositories/care_repository_impl.dart';
import 'features/care/domain/repositories/care_repository.dart';
import 'features/care/domain/usecases/care_usecases.dart';
import 'features/species/data/datasources/species_remote_datasource.dart';
import 'features/species/data/repositories/species_repository_impl.dart';
import 'features/species/domain/repositories/species_repository.dart';
import 'features/species/domain/usecases/species_usecases.dart';
import 'features/species/presentation/bloc/species_bloc.dart';
import 'features/ai_analysis/data/datasources/ai_analysis_remote_datasource.dart';
import 'features/ai_analysis/data/repositories/ai_analysis_repository_impl.dart';
import 'features/ai_analysis/domain/repositories/ai_analysis_repository.dart';
import 'features/ai_analysis/domain/usecases/ai_analysis_usecases.dart';
import 'features/ai_analysis/presentation/bloc/ai_analysis_bloc.dart';
import 'features/symptom/data/datasources/symptom_remote_datasource.dart';
import 'features/symptom/data/repositories/symptom_repository_impl.dart';
import 'features/symptom/domain/repositories/symptom_repository.dart';
import 'features/symptom/domain/usecases/symptom_usecases.dart';
import 'features/symptom/presentation/bloc/symptom_bloc.dart';
import 'features/ai_assistant/data/datasources/ai_assistant_remote_datasource.dart';
import 'features/ai_assistant/data/repositories/ai_assistant_repository_impl.dart';
import 'features/ai_assistant/domain/repositories/ai_assistant_repository.dart';
import 'features/ai_assistant/presentation/bloc/ai_chat_bloc.dart';
import 'features/growth/data/datasources/growth_remote_datasource.dart';
import 'features/growth/data/repositories/growth_repository_impl.dart';
import 'features/growth/domain/repositories/growth_repository.dart';
import 'features/growth/domain/usecases/growth_usecases.dart';
import 'features/growth/presentation/bloc/growth_bloc.dart';

final getIt = GetIt.instance;

Future<void> initDependencies() async {
  // External
  const secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
  );
  getIt.registerLazySingleton<FlutterSecureStorage>(() => secureStorage);

  // Core
  getIt.registerLazySingleton<ApiClient>(
    () => ApiClient(secureStorage: getIt()),
  );

  // Auth Feature - Data Sources
  getIt.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(secureStorage: getIt()),
  );

  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(
      apiClient: getIt(),
      localDataSource: getIt(),
    ),
  );

  // Auth Feature - Repository
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: getIt(),
      localDataSource: getIt(),
    ),
  );

  // Auth Feature - Use Cases
  getIt.registerLazySingleton(() => LoginUseCase(getIt()));
  getIt.registerLazySingleton(() => RegisterUseCase(getIt()));
  getIt.registerLazySingleton(() => LogoutUseCase(getIt()));
  getIt.registerLazySingleton(() => GetCurrentUserUseCase(getIt()));

  // Auth Feature - BLoC
  getIt.registerFactory<AuthBloc>(
    () => AuthBloc(
      loginUseCase: getIt(),
      registerUseCase: getIt(),
      logoutUseCase: getIt(),
      getCurrentUserUseCase: getIt(),
      localDataSource: getIt(),
    ),
  );

  // Care Feature - Data Sources
  getIt.registerLazySingleton<CareRemoteDataSource>(
    () => CareRemoteDataSourceImpl(apiClient: getIt()),
  );

  // Care Feature - Repository
  getIt.registerLazySingleton<CareRepository>(
    () => CareRepositoryImpl(remoteDataSource: getIt()),
  );

  // Care Feature - Use Cases
  getIt.registerLazySingleton(() => WaterPlantUseCase(getIt()));
  getIt.registerLazySingleton(() => FertilizePlantUseCase(getIt()));
  getIt.registerLazySingleton(() => GetCareHistoryUseCase(getIt()));

  // Plant Feature - Data Sources
  getIt.registerLazySingleton<PlantRemoteDataSource>(
    () => PlantRemoteDataSourceImpl(apiClient: getIt()),
  );

  // Plant Feature - Repository
  getIt.registerLazySingleton<PlantRepository>(
    () => PlantRepositoryImpl(remoteDataSource: getIt()),
  );

  // Plant Feature - Use Cases
  getIt.registerLazySingleton(() => GetMyPlantsUseCase(getIt()));
  getIt.registerLazySingleton(() => GetPlantByIdUseCase(getIt()));
  getIt.registerLazySingleton(() => CreatePlantUseCase(getIt()));
  getIt.registerLazySingleton(() => UpdatePlantUseCase(getIt()));
  getIt.registerLazySingleton(() => DeletePlantUseCase(getIt()));

  // Plant Feature - BLoC
  getIt.registerFactory<PlantBloc>(
    () => PlantBloc(
      getMyPlantsUseCase: getIt(),
      getPlantByIdUseCase: getIt(),
      createPlantUseCase: getIt(),
      updatePlantUseCase: getIt(),
      deletePlantUseCase: getIt(),
      waterPlantUseCase: getIt(),
      fertilizePlantUseCase: getIt(),
    ),
  );

  // Species Feature - Data Sources
  getIt.registerLazySingleton<SpeciesRemoteDataSource>(
    () => SpeciesRemoteDataSourceImpl(apiClient: getIt()),
  );

  // Species Feature - Repository
  getIt.registerLazySingleton<SpeciesRepository>(
    () => SpeciesRepositoryImpl(remoteDataSource: getIt()),
  );

  // Species Feature - Use Cases
  getIt.registerLazySingleton(() => GetAllSpeciesUseCase(getIt()));
  getIt.registerLazySingleton(() => GetSpeciesByIdUseCase(getIt()));

  // Species Feature - BLoC
  getIt.registerFactory<SpeciesBloc>(
    () => SpeciesBloc(
      getAllSpeciesUseCase: getIt(),
      getSpeciesByIdUseCase: getIt(),
    ),
  );

  // AI Analysis Feature - Data Sources
  getIt.registerLazySingleton<AIAnalysisRemoteDataSource>(
    () => AIAnalysisRemoteDataSourceImpl(apiClient: getIt()),
  );

  // AI Analysis Feature - Repository
  getIt.registerLazySingleton<AIAnalysisRepository>(
    () => AIAnalysisRepositoryImpl(remoteDataSource: getIt()),
  );

  // AI Analysis Feature - Use Cases
  getIt.registerLazySingleton(() => AnalyzePlantUseCase(getIt()));
  getIt.registerLazySingleton(() => GetLatestAnalysisUseCase(getIt()));
  getIt.registerLazySingleton(() => GetAnalysisHistoryUseCase(getIt()));

  // AI Analysis Feature - BLoC
  getIt.registerFactory<AIAnalysisBloc>(
    () => AIAnalysisBloc(repository: getIt()),
  );

  // Symptom Feature - Data Sources
  getIt.registerLazySingleton<SymptomRemoteDataSource>(
    () => SymptomRemoteDataSourceImpl(apiClient: getIt()),
  );

  // Symptom Feature - Repository
  getIt.registerLazySingleton<SymptomRepository>(
    () => SymptomRepositoryImpl(remoteDataSource: getIt()),
  );

  // Symptom Feature - Use Cases
  getIt.registerLazySingleton(() => GetAllSymptomsUseCase(getIt()));
  getIt.registerLazySingleton(() => RecordSymptomUseCase(getIt()));
  getIt.registerLazySingleton(() => GetPlantSymptomsUseCase(getIt()));
  getIt.registerLazySingleton(() => UpdateSymptomUseCase(getIt()));
  getIt.registerLazySingleton(() => DeleteSymptomUseCase(getIt()));

  // Symptom Feature - BLoC
  getIt.registerFactory<SymptomBloc>(
    () => SymptomBloc(
      getAllSymptomsUseCase: getIt(),
      recordSymptomUseCase: getIt(),
      getPlantSymptomsUseCase: getIt(),
      updateSymptomUseCase: getIt(),
      deleteSymptomUseCase: getIt(),
    ),
  );

  // AI Assistant Feature - Data Sources
  getIt.registerLazySingleton<AIAssistantRemoteDataSource>(
    () => AIAssistantRemoteDataSourceImpl(apiClient: getIt()),
  );

  // AI Assistant Feature - Repository
  getIt.registerLazySingleton<AIAssistantRepository>(
    () => AIAssistantRepositoryImpl(remoteDataSource: getIt()),
  );

  // AI Assistant Feature - BLoC (singleton để giữ chat history khi thoát)
  getIt.registerLazySingleton<AIChatBloc>(
    () => AIChatBloc(repository: getIt()),
  );

  // Growth Feature - Data Sources
  getIt.registerLazySingleton<GrowthRemoteDataSource>(
    () => GrowthRemoteDataSourceImpl(apiClient: getIt()),
  );

  // Growth Feature - Repository
  getIt.registerLazySingleton<GrowthRepository>(
    () => GrowthRepositoryImpl(remoteDataSource: getIt()),
  );

  // Growth Feature - Use Cases
  getIt.registerLazySingleton(() => LogGrowthUseCase(getIt()));
  getIt.registerLazySingleton(() => GetGrowthHistoryUseCase(getIt()));

  // Growth Feature - BLoC
  getIt.registerFactory<GrowthBloc>(
    () => GrowthBloc(
      logGrowthUseCase: getIt(),
      getGrowthHistoryUseCase: getIt(),
    ),
  );
}
