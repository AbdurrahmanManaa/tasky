import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/helpers/build_confirmation_dialog.dart';
import 'package:tasky/core/services/get_it_service.dart';
import 'package:tasky/features/tasks/data/models/task_model.dart';
import 'package:tasky/features/tasks/presentation/view_model/task_form_cubit/task_form_cubit.dart';
import 'package:tasky/features/tasks/presentation/views/widgets/task_form_app_bar.dart';
import 'package:tasky/features/tasks/presentation/views/widgets/task_form_view_body_bloc_listener.dart';

class TaskFormView extends StatelessWidget {
  const TaskFormView({super.key, this.isEditMode = false, this.task});

  static const String routeName = '/taskForm';
  final bool isEditMode;
  final TaskModel? task;

  @override
  Widget build(BuildContext context) {
    final TaskModel? argTask =
        ModalRoute.of(context)?.settings.arguments as TaskModel?;

    final currentTask = task ?? argTask;

    final bool hasTask = currentTask != null;

    final bool isReadOnly =
        hasTask && (currentTask.isCompleted || currentTask.isTrashed);

    return BlocProvider(
      create: (context) => getIt<TaskFormCubit>(),

      child: Builder(
        builder: (newContext) {
          return BlocBuilder<TaskFormCubit, TaskFormState>(
            buildWhen: (previous, current) => current is TaskFormModifiedStatus,

            builder: (blocContext, state) {
              final String appBarTitle = isReadOnly
                  ? 'tasks.task_details'.tr()
                  : (hasTask ? 'tasks.edit_task'.tr() : 'tasks.new_task'.tr());

              final bool isModified = state is TaskFormModifiedStatus
                  ? state.isModified
                  : false;

              final bool canPop = isReadOnly || !isModified;

              return PopScope(
                canPop: canPop,

                onPopInvokedWithResult: (didPop, result) async {
                  if (didPop) return;

                  final shouldPop = await buildConfirmationDialog(
                    context: newContext,

                    title: 'confirmDialog.discard_changes_title'.tr(),

                    content: 'confirmDialog.discard_changes_confirm'.tr(),

                    cancelText: 'general.keep_editing'.tr(),

                    confirmText: 'general.discard'.tr(),
                  );

                  if (shouldPop == true && newContext.mounted) {
                    Navigator.pop(newContext);
                  }
                },

                child: Scaffold(
                  appBar: TaskFormAppBar(
                    currentTask: currentTask,

                    appBarTitle: appBarTitle,
                  ),

                  body: SafeArea(
                    child: TaskFormViewBodyBlocListener(task: currentTask),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
