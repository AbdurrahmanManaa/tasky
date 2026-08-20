import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/app_view.dart';
import 'package:tasky/core/services/get_it_service.dart';
import 'package:tasky/core/presentation/view_model/session_cubit/session_cubit.dart';
import 'package:tasky/core/presentation/view_model/settings_cubit/settings_cubit.dart';
import 'package:tasky/features/auth/presentation/view_model/auth_cubit/auth_cubit.dart';
import 'package:tasky/features/tasks/presentation/view_model/category_cubit/category_cubit.dart';
import 'package:tasky/initialize_app.dart';

void main() async {
  await initializeApp();
  runApp(const Tasky());
}

class Tasky extends StatelessWidget {
  const Tasky({super.key});

  @override
  Widget build(BuildContext context) {
    return EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: MultiBlocProvider(
        providers: [
          BlocProvider<SessionCubit>(
            create: (context) => getIt<SessionCubit>(),
          ),
          BlocProvider(create: (context) => getIt<SettingsCubit>()),
          BlocProvider<AuthCubit>(create: (context) => getIt<AuthCubit>()),
          BlocProvider<CategoryCubit>(
            create: (context) => getIt<CategoryCubit>()..getCategories(),
          ),
        ],
        child: const AppView(),
      ),
    );
  }
}
