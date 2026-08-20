import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:tasky/constants.dart';
import 'package:tasky/core/helpers/build_modal_bottom_sheet.dart';
import 'package:tasky/core/helpers/build_snackbar.dart';
import 'package:tasky/core/presentation/view_model/settings_cubit/settings_cubit.dart';
import 'package:tasky/core/services/get_it_service.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/core/widgets/custom_button.dart';
import 'package:tasky/core/widgets/custom_text_form_field.dart';
import 'package:tasky/core/widgets/header_title.dart';
import 'package:tasky/features/tasks/data/models/task_model.dart';
import 'package:tasky/features/tasks/presentation/view_model/task_form_cubit/task_form_cubit.dart';

class QuickAddTaskModalSheet extends StatelessWidget {
  const QuickAddTaskModalSheet({super.key});

  static void show(BuildContext context) {
    buildModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => const QuickAddTaskModalSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    AutovalidateMode autovalidateMode = AutovalidateMode.disabled;
    String taskName = '';
    String? taskDescription;

    return BlocProvider(
      create: (blocContext) => getIt<TaskFormCubit>(),
      child: BlocListener<TaskFormCubit, TaskFormState>(
        listenWhen: (previous, current) =>
            current is TaskFormActionSuccess || current is TaskFormError,
        listener: (listenerContext, state) {
          if (state is TaskFormActionSuccess) {
            Navigator.pop(listenerContext);
            if (state.messageKey != null) {
              buildSnackbar(listenerContext, state.messageKey!.tr());
            }
          } else if (state is TaskFormError) {
            buildSnackbar(listenerContext, state.message, isError: true);
          }
        },
        child: StatefulBuilder(
          builder: (modalContext, setModalState) {
            return SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.only(
                  left: kHorizontalPadding,
                  right: kHorizontalPadding,
                  top: kHorizontalPadding,
                  bottom: MediaQuery.of(modalContext).viewInsets.bottom + 16,
                ),
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    autovalidateMode: autovalidateMode,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              onPressed: () => Navigator.pop(modalContext),
                              icon: Icon(
                                Icons.close_outlined,
                                color: modalContext.color.iconPrimary,
                              ),
                            ),
                            HeaderTitle(title: 'tasks.create_new_task'.tr()),
                            const SizedBox(width: 48),
                          ],
                        ),
                        const SizedBox(height: 8),
                        CustomTextFormField(
                          hintText: 'fields.task_title'.tr(),
                          isDialogField: true,
                          autofocus: true,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'validation.task_name_required'.tr();
                            }
                            return null;
                          },
                          onSaved: (value) {
                            taskName = value!;
                          },
                          textInputAction: TextInputAction.next,
                        ),
                        const SizedBox(height: 16),
                        CustomTextFormField(
                          hintText: 'fields.task_description_optional'.tr(),
                          isDialogField: true,
                          onSaved: (value) {
                            final trimmed = value?.trim();
                            taskDescription =
                                (trimmed == null || trimmed.isEmpty)
                                ? null
                                : trimmed;
                          },
                          keyboardType: TextInputType.multiline,
                          textInputAction: TextInputAction.newline,
                          maxLines: 5,
                        ),
                        const SizedBox(height: 24),
                        CustomButton(
                          title: 'tasks.add_task'.tr(),
                          onPressed: () async {
                            if (formKey.currentState!.validate()) {
                              formKey.currentState!.save();
                              FocusScope.of(modalContext).unfocus();

                              final task = TaskModel()
                                ..title = taskName.trim()
                                ..description = taskDescription?.trim();

                              final isNotificationsOn = modalContext
                                  .read<SettingsCubit>()
                                  .state
                                  .notificationsEnabled;

                              await modalContext.read<TaskFormCubit>().saveTask(
                                task,
                                notificationsEnabled: isNotificationsOn,
                              );
                            } else {
                              setModalState(() {
                                autovalidateMode = AutovalidateMode.always;
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
