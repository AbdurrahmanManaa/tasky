import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:tasky/core/services/get_it_service.dart';
import 'package:tasky/core/services/notification_service.dart';
import 'package:tasky/core/services/work_manager_service.dart';
import 'package:tasky/custom_bloc_observer.dart';

Future<void> initializeApp() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  HydratedBloc.storage = await HydratedStorage.build(
    storageDirectory: HydratedStorageDirectory(
      (await getApplicationDocumentsDirectory()).path,
    ),
  );
  Bloc.observer = CustomBlocObserver();
  await setupServiceLocator();
  await getIt<NotificationService>().initialize();
  await SyncService.initialize();
}
