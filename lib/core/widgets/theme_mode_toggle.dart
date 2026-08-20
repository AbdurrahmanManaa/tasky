import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:tasky/core/utils/app_assets.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/core/presentation/view_model/settings_cubit/settings_cubit.dart';
import 'package:tasky/core/presentation/view_model/settings_cubit/settings_state.dart';

class ThemeModeToggle extends StatelessWidget {
  const ThemeModeToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.color;
    final isPlatformDark = Theme.of(context).brightness == Brightness.dark;

    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, state) {
        final isCurrentlyDark = state.themeMode == ThemeMode.system
            ? MediaQuery.platformBrightnessOf(context) == Brightness.dark
            : state.themeMode == ThemeMode.dark;

        return IconButton(
          onPressed: () {
            context.read<SettingsCubit>().updateThemeMode(
              isCurrentlyDark ? ThemeMode.light : ThemeMode.dark,
            );
          },
          icon: SvgPicture.asset(
            isCurrentlyDark
                ? AppAssets.imagesLightModeHome
                : AppAssets.imagesDarkModeSettings,
            width: 24,
            height: 24,
            colorFilter: ColorFilter.mode(
              context.color.iconPrimary,
              BlendMode.srcIn,
            ),
          ),
          constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          padding: const EdgeInsets.all(8),
          style: IconButton.styleFrom(
            backgroundColor: colors.surface,
            shape: const CircleBorder(),
            side: isPlatformDark
                ? BorderSide.none
                : BorderSide(color: colors.border, width: 1),
          ),
        );
      },
    );
  }
}
