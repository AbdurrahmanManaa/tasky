import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/constants.dart';
import 'package:tasky/core/services/isar_service.dart';
import 'package:tasky/core/services/notification_service.dart';
import 'package:tasky/core/services/supabase_auth_service.dart';
import 'package:tasky/core/services/supabase_storage_service.dart';
import 'package:tasky/core/presentation/view_model/session_cubit/session_cubit.dart';
import 'package:tasky/core/presentation/view_model/settings_cubit/settings_cubit.dart';
import 'package:tasky/features/auth/data/repos/auth_repo_impl.dart';
import 'package:tasky/features/auth/data/repos/auth_repo.dart';
import 'package:tasky/features/auth/presentation/view_model/auth_cubit/auth_cubit.dart';
import 'package:tasky/features/settings/data/repos/image_repo.dart';
import 'package:tasky/features/settings/data/repos/image_repo_impl.dart';
import 'package:tasky/features/settings/presentation/view_model/profile_cubit/profile_cubit.dart';
import 'package:tasky/features/tasks/data/repos/category_repo.dart';
import 'package:tasky/features/tasks/data/repos/category_repo_impl.dart';
import 'package:tasky/features/tasks/data/repos/task_repo.dart';
import 'package:tasky/features/tasks/data/repos/task_repo_impl.dart';
import 'package:tasky/features/tasks/presentation/view_model/stats_cubit/stats_cubit.dart';
import 'package:tasky/features/tasks/presentation/view_model/task_form_cubit/task_form_cubit.dart';
import 'package:tasky/features/tasks/presentation/view_model/all_tasks_cubit/all_tasks_cubit.dart';
import 'package:tasky/features/tasks/presentation/view_model/category_cubit/category_cubit.dart';
import 'package:tasky/features/tasks/presentation/view_model/dashboard_cubit/dashboard_cubit.dart';

final getIt = GetIt.instance;

Future<void> setupServiceLocator() async {
  await Supabase.initialize(url: kSupabaseUrl, publishableKey: kSupabaseKey);

  getIt.registerLazySingleton<SupabaseClient>(() => Supabase.instance.client);
  getIt.registerLazySingleton<SupabaseAuthService>(
    () => SupabaseAuthService(getIt<SupabaseClient>()),
  );
  getIt.registerLazySingleton<SupabaseStorageService>(
    () => SupabaseStorageService(getIt<SupabaseClient>()),
  );

  getIt.registerLazySingleton<NotificationService>(() => NotificationService());

  final isarService = IsarService();
  await isarService.initialize();
  getIt.registerSingleton<IsarService>(isarService);

  getIt.registerLazySingleton<AuthRepo>(
    () => AuthRepoImpl(getIt<SupabaseAuthService>(), getIt<IsarService>()),
  );
  getIt.registerSingleton<ImageRepo>(
    ImageRepoImpl(getIt<SupabaseStorageService>()),
  );
  getIt.registerSingleton<TaskRepo>(TaskRepoImpl(getIt<IsarService>()));
  getIt.registerSingleton<CategoryRepo>(CategoryRepoImpl(getIt<IsarService>()));

  getIt.registerSingleton<SessionCubit>(
    SessionCubit(getIt<AuthRepo>(), getIt<IsarService>()),
  );

  getIt.registerSingleton<SettingsCubit>(SettingsCubit());

  getIt.registerFactory<AuthCubit>(() => AuthCubit(getIt<AuthRepo>()));

  getIt.registerFactory<ProfileCubit>(() => ProfileCubit(getIt<IsarService>()));

  getIt.registerFactory<DashboardCubit>(
    () => DashboardCubit(getIt<TaskRepo>(), getIt<SessionCubit>()),
  );

  getIt.registerFactory<AllTasksCubit>(
    () => AllTasksCubit(getIt<TaskRepo>(), getIt<SessionCubit>()),
  );

  getIt.registerFactory<TaskFormCubit>(
    () => TaskFormCubit(getIt<TaskRepo>(), getIt<SessionCubit>()),
  );

  getIt.registerFactory<CategoryCubit>(
    () => CategoryCubit(getIt<CategoryRepo>(), getIt<SessionCubit>()),
  );

  getIt.registerFactory<StatsCubit>(
    () => StatsCubit(getIt<IsarService>(), getIt<SessionCubit>()),
  );
}
