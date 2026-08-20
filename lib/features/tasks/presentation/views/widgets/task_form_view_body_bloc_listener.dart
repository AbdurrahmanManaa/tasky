import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/helpers/build_snackbar.dart';
import 'package:tasky/features/tasks/data/models/task_model.dart';
import 'package:tasky/features/tasks/presentation/view_model/task_form_cubit/task_form_cubit.dart';
import 'package:tasky/features/tasks/presentation/views/widgets/task_form_view_body.dart';

class TaskFormViewBodyBlocListener extends StatelessWidget {
  const TaskFormViewBodyBlocListener({super.key, this.task});
  final TaskModel? task;

  @override
  Widget build(BuildContext context) {
    return BlocListener<TaskFormCubit, TaskFormState>(
      listenWhen: (previous, current) =>
          current is TaskFormActionSuccess || current is TaskFormError,

      listener: (context, state) {
        if (state is TaskFormActionSuccess) {
          Navigator.pop(context);

          if (state.messageKey != null) {
            buildSnackbar(context, state.messageKey!.tr());
          }
        } else if (state is TaskFormError) {
          buildSnackbar(context, state.message, isError: true);
        }
      },

      child: TaskFormViewBody(task: task),
    );
  }
}
