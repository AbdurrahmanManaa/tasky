import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/constants.dart';
import 'package:tasky/core/presentation/view_model/settings_cubit/settings_cubit.dart';
import 'package:tasky/core/presentation/view_model/settings_cubit/settings_state.dart';
import 'package:tasky/core/presentation/views/change_email_view.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/core/presentation/view_model/session_cubit/session_cubit.dart';
import 'package:tasky/core/widgets/custom_button.dart';
import 'package:tasky/core/widgets/custom_text_form_field.dart';
import 'package:tasky/core/widgets/data_sync_status_banner.dart';
import 'package:tasky/core/widgets/header_title.dart';
import 'package:tasky/core/widgets/require_online_guard.dart';
import 'package:tasky/features/settings/presentation/view_model/profile_cubit/profile_cubit.dart';
import 'package:tasky/core/presentation/views/widgets/independent_user_avatar.dart';

class UserDetailsViewBody extends StatefulWidget {
  const UserDetailsViewBody({super.key});

  @override
  State<UserDetailsViewBody> createState() => _UserDetailsViewBodyState();
}

class _UserDetailsViewBodyState extends State<UserDetailsViewBody> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  late final TextEditingController _nameController;
  late final TextEditingController _motivationQuoteController;

  bool _isModified = false;

  @override
  void initState() {
    super.initState();
    final sessionState = context.read<SessionCubit>().state;
    if (sessionState is SessionAuthenticated) {
      final user = sessionState.user;

      _nameController = TextEditingController(text: user.name);
      _motivationQuoteController = TextEditingController(
        text: user.motivationQuote ?? '',
      );
    } else {
      _nameController = TextEditingController();
      _motivationQuoteController = TextEditingController();
    }

    _setupListeners();
  }

  void _setupListeners() {
    _nameController.addListener(_checkModificationStatus);
    _motivationQuoteController.addListener(_checkModificationStatus);
  }

  @override
  void dispose() {
    _nameController.removeListener(_checkModificationStatus);
    _motivationQuoteController.removeListener(_checkModificationStatus);
    _nameController.dispose();
    _motivationQuoteController.dispose();
    super.dispose();
  }

  void _checkModificationStatus() {
    final sessionState = context.read<SessionCubit>().state;
    if (sessionState is! SessionAuthenticated) return;
    final user = sessionState.user;

    final currentName = _nameController.text.trim();
    final currentQuote = _motivationQuoteController.text.trim();

    final hasChanges =
        currentName != user.name ||
        currentQuote != (user.motivationQuote ?? '');

    context.read<ProfileCubit>().updateModificationStatus(hasChanges);

    if (_isModified != hasChanges) {
      setState(() {
        _isModified = hasChanges;
      });
    }
  }

  void _onSaveChanges() async {
    if (_formKey.currentState!.validate()) {
      FocusScope.of(context).unfocus();

      await context.read<ProfileCubit>().updateProfile(
        newName: _nameController.text.trim(),
        newMotivationQuote: _motivationQuoteController.text.trim(),
      );

      if (mounted) {
        setState(() => _isModified = false);
      }
    } else {
      setState(() {
        _autovalidateMode = AutovalidateMode.always;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final sessionState = context.watch<SessionCubit>().state;
    if (sessionState is! SessionAuthenticated) return const SizedBox.shrink();
    final user = sessionState.user;

    return BlocBuilder<SettingsCubit, SettingsState>(
      buildWhen: (previous, current) => previous.isOnline != current.isOnline,
      builder: (context, settingsState) {
        final isOnline = settingsState.isOnline;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: kHorizontalPadding),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              autovalidateMode: _autovalidateMode,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  const IndependentUserAvatar(),
                  const SizedBox(height: 16),
                  DataSyncStatusBanner(isSynced: user.isSynced),
                  const SizedBox(height: 16),
                  HeaderTitle(title: 'fields.email'.tr()),
                  const SizedBox(height: 8),
                  RequireOnlineGuard(
                    isOnline: isOnline,
                    borderRadius: BorderRadius.circular(16),
                    offlineErrorMessage: 'offline_errors.change_email'.tr(),
                    child: CustomTextFormField(
                      initialValue: user.email,
                      suffixIcon: TextButton(
                        style: TextButton.styleFrom(
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () {
                          Navigator.pushNamed(
                            context,
                            ChangeEmailView.routeName,
                            arguments: user.email,
                          );
                        },
                        child: Text(
                          'general.change'.tr(),
                          style: TextStyle(
                            color: context.color.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      readOnly: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                  HeaderTitle(title: 'fields.name'.tr()),
                  const SizedBox(height: 8),
                  CustomTextFormField(
                    controller: _nameController,
                    hintText: 'fields.name'.tr(),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'validation.name_required'.tr();
                      }
                      final v = value.trim();
                      if (v.length < 2 || v.length > 50) {
                        return 'validation.name_length'.tr();
                      }
                      if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(v)) {
                        return 'validation.letters_only'.tr();
                      }
                      return null;
                    },
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  HeaderTitle(title: 'fields.motivation_quote'.tr()),
                  const SizedBox(height: 8),
                  CustomTextFormField(
                    controller: _motivationQuoteController,
                    hintText: 'fields.motivation_quote_optional'.tr(),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return null;
                      }
                      if (value.trim().length > 120) {
                        return 'validation.max_characters'.tr();
                      }
                      return null;
                    },
                    keyboardType: TextInputType.multiline,
                    textInputAction: TextInputAction.newline,
                    maxLines: 5,
                  ),
                  const SizedBox(height: 24),
                  CustomButton(
                    title: 'general.save_changes'.tr(),
                    onPressed: !_isModified ? null : _onSaveChanges,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
