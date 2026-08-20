part of 'task_form_cubit.dart';

sealed class TaskFormState extends Equatable {
  const TaskFormState();

  @override
  List<Object?> get props => [];
}

final class TaskFormInitial extends TaskFormState {}

class TaskFormModifiedStatus extends TaskFormState {
  final bool isModified;
  const TaskFormModifiedStatus({required this.isModified});

  @override
  List<Object?> get props => [isModified];
}

final class TaskFormActionSuccess extends TaskFormState {
  final String? messageKey;
  const TaskFormActionSuccess({this.messageKey});

  @override
  List<Object?> get props => [messageKey];
}

final class TaskFormError extends TaskFormState {
  final String message;
  const TaskFormError(this.message);

  @override
  List<Object?> get props => [message];
}
