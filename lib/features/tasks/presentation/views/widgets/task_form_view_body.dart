import 'dart:io';

import 'package:collection/collection.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pro_image_editor/plugins/mime/mime.dart';
import 'package:tasky/constants.dart';
import 'package:tasky/core/helpers/attachment_handler.dart';
import 'package:tasky/core/helpers/build_snackbar.dart';
import 'package:tasky/core/helpers/date_time_pickers.dart';
import 'package:tasky/core/presentation/view_model/session_cubit/session_cubit.dart';
import 'package:tasky/core/services/get_it_service.dart';
import 'package:tasky/core/services/isar_service.dart';
import 'package:tasky/core/presentation/view_model/settings_cubit/settings_cubit.dart';
import 'package:tasky/core/widgets/custom_button.dart';
import 'package:tasky/features/tasks/data/models/task_model.dart';
import 'package:tasky/features/tasks/presentation/view_model/task_form_cubit/task_form_cubit.dart';
import 'package:tasky/features/tasks/presentation/views/widgets/attachments_section.dart';
import 'package:tasky/features/tasks/presentation/views/widgets/categories_section.dart';
import 'package:tasky/features/tasks/presentation/views/widgets/record_dialog.dart';
import 'package:tasky/features/tasks/presentation/views/widgets/priority_and_status_section.dart';
import 'package:tasky/features/tasks/presentation/views/widgets/read_only_banner.dart';
import 'package:tasky/features/tasks/presentation/views/widgets/reminder_section.dart';
import 'package:tasky/features/tasks/presentation/views/widgets/subtask_modal_sheet.dart';
import 'package:tasky/features/tasks/presentation/views/widgets/subtasks_section.dart';
import 'package:tasky/features/tasks/presentation/views/widgets/task_details_section.dart';
import 'package:uuid/uuid.dart';

enum OffsetUnit { minutes, hours, days }

class TaskFormViewBody extends StatefulWidget {
  const TaskFormViewBody({super.key, this.task});

  final TaskModel? task;

  @override
  State<TaskFormViewBody> createState() => _TaskFormViewBodyState();
}

class _TaskFormViewBodyState extends State<TaskFormViewBody>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  bool get _isEditMode => widget.task != null;
  late bool _isReadOnly;

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _dateController;
  late final TextEditingController _timeController;
  late final TextEditingController _offsetController;

  final FocusNode _offsetFocusNode = FocusNode();

  late Set<int> _selectedCategoryIds;
  late bool _isHighPriority;
  late bool _isCompleted;
  DateTime? _selectedDueDate;
  late OffsetUnit _selectedUnit;
  late bool _isReminderEnabled;
  late List<Subtask> _subtasks;
  late List<Attachment> _attachments;
  bool _isModified = false;

  final AttachmentHandler _attachmentHandler = AttachmentHandler();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    final task = widget.task;

    _isReadOnly = task != null && (task.isCompleted || task.isTrashed);

    _titleController = TextEditingController(text: task?.title ?? '');
    _descriptionController = TextEditingController(
      text: task?.description ?? '',
    );
    _dateController = TextEditingController();
    _timeController = TextEditingController();
    _offsetController = TextEditingController();

    _selectedCategoryIds = task?.categoryIsarIds.toSet() ?? {};
    _isHighPriority = task?.isHighPriority ?? false;
    _isCompleted = task?.isCompleted ?? false;
    _selectedDueDate = task?.dueAt;
    _selectedUnit = OffsetUnit.minutes;
    _isReminderEnabled = task?.reminderAt != null;
    _subtasks = widget.task != null
        ? List<Subtask>.from(widget.task!.subtasks)
        : [];
    _attachments = widget.task != null
        ? List<Attachment>.from(widget.task!.attachments)
        : [];

    _initializeDateTimeAndOffset(task);
    _setupListeners();

    if (_isEditMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkForExternalDatabaseUpdates(forceSync: true);
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;

    if (state == AppLifecycleState.resumed && _isEditMode) {
      _checkForExternalDatabaseUpdates();
    }
  }

  Future<void> _checkForExternalDatabaseUpdates({
    bool forceSync = false,
  }) async {
    if (widget.task == null) return;

    if (!mounted) return;

    final isarService = getIt<IsarService>();

    final freshTask = await isarService.isar.taskModels.get(
      widget.task!.isarId,
    );

    if (freshTask != null && mounted) {
      final reminderChanged =
          (freshTask.reminderAt?.millisecondsSinceEpoch !=
          widget.task!.reminderAt?.millisecondsSinceEpoch);
      final dueChanged =
          (freshTask.dueAt?.millisecondsSinceEpoch !=
          widget.task!.dueAt?.millisecondsSinceEpoch);
      final completionChanged = freshTask.isCompleted != _isCompleted;
      final listsChanged =
          freshTask.subtasks.length != widget.task!.subtasks.length ||
          freshTask.attachments.length != widget.task!.attachments.length;

      final valuesChanged =
          forceSync ||
          reminderChanged ||
          dueChanged ||
          completionChanged ||
          listsChanged;

      if (valuesChanged) {
        setState(() {
          _selectedDueDate = freshTask.dueAt;
          _isReminderEnabled = freshTask.reminderAt != null;
          _isCompleted = freshTask.isCompleted;
          _isReadOnly = freshTask.isCompleted || freshTask.isTrashed;
          _isModified = false;

          _titleController.text = freshTask.title;
          _descriptionController.text = freshTask.description ?? '';
          _selectedCategoryIds = freshTask.categoryIsarIds.toSet();
          _isHighPriority = freshTask.isHighPriority;
          _subtasks = List<Subtask>.from(freshTask.subtasks);
          _attachments = List<Attachment>.from(freshTask.attachments);

          _initializeDateTimeAndOffset(freshTask);
        });

        if (mounted) {
          context.read<TaskFormCubit>().updateModificationStatus(false);
        }
      }
    }
  }

  void _initializeDateTimeAndOffset(TaskModel? task) {
    if (_selectedDueDate != null) {
      final localDueDate = _selectedDueDate!.toLocal();
      _dateController.text = DateFormat('yyyy-MM-dd').format(localDueDate);
      _timeController.text = DateFormat('hh:mm a').format(localDueDate);

      if (task?.reminderAt != null) {
        final localReminderAt = task!.reminderAt!.toLocal();
        final difference = localDueDate.difference(localReminderAt);

        if (difference.inMinutes >= 0) {
          if (difference.inMinutes == 0) {
            _selectedUnit = OffsetUnit.minutes;
            _offsetController.text = "0";
          } else if (difference.inMinutes % 1440 == 0) {
            _selectedUnit = OffsetUnit.days;
            _offsetController.text = difference.inDays.toString();
          } else if (difference.inMinutes % 60 == 0) {
            _selectedUnit = OffsetUnit.hours;
            _offsetController.text = difference.inHours.toString();
          } else {
            _selectedUnit = OffsetUnit.minutes;
            _offsetController.text = difference.inMinutes.toString();
          }
        } else {
          _selectedUnit = OffsetUnit.minutes;
          _offsetController.text = "0";
        }
      } else {
        _offsetController.text = "0";
      }
    } else {
      _dateController.text = '';
      _timeController.text = '';
      _offsetController.text = "0";
    }
  }

  void _setupListeners() {
    _offsetFocusNode.addListener(() {
      if (_offsetFocusNode.hasFocus && _offsetController.text == "0") {
        _offsetController.clear();
      } else if (!_offsetFocusNode.hasFocus &&
          _offsetController.text.trim().isEmpty) {
        _offsetController.text = "0";
      }
    });

    _titleController.addListener(_checkChanges);
    _descriptionController.addListener(_checkChanges);
    _offsetController.addListener(() {
      setState(() {});
      _checkChanges();
    });
  }

  void _onReminderToggleChanged(bool value) {
    if (_isReadOnly) return;
    setState(() {
      _isReminderEnabled = value;
      if (!value) {
        _offsetController.text = "0";
      }
    });
    _checkChanges();
  }

  bool _areAttachmentListsEqual(
    List<Attachment> current,
    List<Attachment> original,
  ) {
    if (current.length != original.length) return false;

    for (int i = 0; i < current.length; i++) {
      final a = current[i];
      final b = original[i];

      if (a.id != b.id ||
          a.localFilePath != b.localFilePath ||
          a.fileUrl != b.fileUrl) {
        return false;
      }
    }

    return true;
  }

  void _checkChanges() {
    bool changed = false;

    if (_isEditMode) {
      final task = widget.task!;

      final categoriesChanged = !const SetEquality().equals(
        _selectedCategoryIds,
        task.categoryIsarIds.toSet(),
      );

      final calculatedReminder = _calculateReminderDateTime();

      final reminderChanged =
          (calculatedReminder == null && task.reminderAt != null) ||
          (calculatedReminder != null && task.reminderAt == null) ||
          (calculatedReminder != null &&
              task.reminderAt != null &&
              calculatedReminder.millisecondsSinceEpoch !=
                  task.reminderAt!.millisecondsSinceEpoch);

      final dueChanged =
          (_selectedDueDate == null && task.dueAt != null) ||
          (_selectedDueDate != null && task.dueAt == null) ||
          (_selectedDueDate != null &&
              task.dueAt != null &&
              _selectedDueDate!.millisecondsSinceEpoch !=
                  task.dueAt!.millisecondsSinceEpoch);

      final currentSubtasksJson = _subtasks.map((e) => e.toJson()).toList();
      final originalSubtasksJson = task.subtasks
          .map((e) => e.toJson())
          .toList();
      final subtasksChanged = !const DeepCollectionEquality().equals(
        currentSubtasksJson,
        originalSubtasksJson,
      );

      final hasRemovedAttachments = _attachments.any(
        (att) => att.localFilePath == "a_file_removed",
      );

      final activeAttachments = _attachments
          .where((att) => att.localFilePath != "a_file_removed")
          .toList();

      final attachmentsCountChanged =
          activeAttachments.length != task.attachments.length;

      final attachmentsChanged =
          hasRemovedAttachments ||
          attachmentsCountChanged ||
          !_areAttachmentListsEqual(_attachments, task.attachments);

      changed =
          _titleController.text.trim() != task.title ||
          _descriptionController.text.trim() != (task.description ?? '') ||
          _isHighPriority != task.isHighPriority ||
          _isCompleted != task.isCompleted ||
          categoriesChanged ||
          dueChanged ||
          reminderChanged ||
          subtasksChanged ||
          attachmentsChanged;
    } else {
      final activeAttachments = _attachments
          .where((att) => att.localFilePath != "a_file_removed")
          .toList();

      changed =
          _titleController.text.trim().isNotEmpty ||
          _descriptionController.text.trim().isNotEmpty ||
          _selectedCategoryIds.isNotEmpty ||
          _selectedDueDate != null ||
          _isHighPriority == true ||
          _subtasks.isNotEmpty ||
          activeAttachments.isNotEmpty;
    }

    if (changed != _isModified) {
      setState(() => _isModified = changed);
      context.read<TaskFormCubit>().updateModificationStatus(changed);
    }
  }

  DateTime? _calculateReminderDateTime() {
    if (_selectedDueDate == null || !_isReminderEnabled) return null;

    final int offsetValue = int.tryParse(_offsetController.text) ?? 0;
    if (offsetValue <= 0) return _selectedDueDate;

    switch (_selectedUnit) {
      case OffsetUnit.minutes:
        return _selectedDueDate!.subtract(Duration(minutes: offsetValue));
      case OffsetUnit.hours:
        return _selectedDueDate!.subtract(Duration(hours: offsetValue));
      case OffsetUnit.days:
        return _selectedDueDate!.subtract(Duration(days: offsetValue));
    }
  }

  String _getReminderSummary() {
    final int offsetValue = int.tryParse(_offsetController.text) ?? 0;

    if (offsetValue == 0) {
      return 'reminder.at_time_of_event'.tr();
    }

    final String keySuffix = offsetValue == 1 ? '_singular' : '';
    final String translatedUnit = 'reminder.${_selectedUnit.name}$keySuffix'
        .tr()
        .toLowerCase();

    return 'reminder.time_before_event'.tr(
      namedArgs: {'value': offsetValue.toString(), 'unit': translatedUnit},
    );
  }

  bool _isReminderTimeValid() {
    if (!_isReminderEnabled) return true;
    final reminderTime = _calculateReminderDateTime();
    if (reminderTime == null) return true;
    return reminderTime.isAfter(DateTime.now().toUtc());
  }

  void _updateDateTimeDisplay() {
    if (_selectedDueDate == null) {
      _dateController.text = '';
      _timeController.text = '';
    } else {
      final localDate = _selectedDueDate!.toLocal();
      _dateController.text = DateFormat('yyyy-MM-dd').format(localDate);
      _timeController.text = DateFormat('hh:mm a').format(localDate);
    }
    _checkChanges();
  }

  Future<void> _pickDate() async {
    if (_isReadOnly) return;

    final initialLocal = _selectedDueDate?.toLocal();

    final DateTime? pickedDate = await DateTimePickers.pickDate(
      context: context,
      initialDate: initialLocal,
      isEditMode: _isEditMode,
    );

    if (pickedDate == null) return;

    setState(() {
      _selectedDueDate = pickedDate.toUtc();
      _updateDateTimeDisplay();
    });
  }

  Future<void> _pickTime() async {
    if (_isReadOnly) return;

    final initialLocal = _selectedDueDate?.toLocal();

    final DateTime? pickedTime = await DateTimePickers.pickTime(
      context: context,
      baseDate: initialLocal,
    );

    if (pickedTime == null) return;

    setState(() {
      _selectedDueDate = pickedTime.toUtc();
      _updateDateTimeDisplay();
    });
  }

  bool _isOffsetValueWithinBounds() {
    final int offsetValue = int.tryParse(_offsetController.text) ?? 0;
    if (offsetValue < 0) return false;

    switch (_selectedUnit) {
      case OffsetUnit.minutes:
        return offsetValue <= 90;
      case OffsetUnit.hours:
        return offsetValue <= 24;
      case OffsetUnit.days:
        return offsetValue <= 30;
    }
  }

  void _sortSubtasks() {
    _subtasks.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }

      final aTime = a.editedAt ?? a.createdAt ?? DateTime(0);
      final bTime = b.editedAt ?? b.createdAt ?? DateTime(0);
      return bTime.compareTo(aTime);
    });
  }

  void _showSubtaskModal(BuildContext context, {Subtask? existingSubtask}) {
    SubtaskModalSheet.show(
      context,
      initialTitle: existingSubtask?.title,
      onSaved: (cleanTitle) {
        setState(() {
          if (existingSubtask != null) {
            final index = _subtasks.indexOf(existingSubtask);
            if (index != -1 && existingSubtask.title != cleanTitle) {
              _subtasks[index] = existingSubtask.copyWith(
                title: cleanTitle,
                editedAt: DateTime.now().toUtc(),
              );
            }
          } else {
            final now = DateTime.now().toUtc();
            final newSubtask = Subtask(
              id: const Uuid().v4(),
              title: cleanTitle,
              isCompleted: false,
              createdAt: now,
              editedAt: now,
            );
            _subtasks.add(newSubtask);
          }
          _sortSubtasks();
        });
        _checkChanges();
      },
    );
  }

  Future<void> _onRecordSpeech() async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => const RecordDialog(),
    );

    if (result != null && result.isNotEmpty) {
      final audioAttachment = await _attachmentHandler.processRecordedAudio(
        result,
      );

      if (audioAttachment != null && mounted) {
        setState(() {
          _attachments.add(audioAttachment);
        });
        _checkChanges();
      }
    }
  }

  Future<void> _onAddAttachment() async {
    if (_isReadOnly) return;

    final activeAttachments = _attachments
        .where((att) => att.localFilePath != "a_file_removed")
        .toList();

    final int currentTotalBytes = activeAttachments.fold(
      0,
      (sum, att) => sum + (att.sizeInBytes ?? 0),
    );

    final int remainingBytes =
        AttachmentHandler.globalMaxSizeBytes - currentTotalBytes;

    if (remainingBytes <= 0) {
      buildSnackbar(
        context,
        'attachments.storage_limit_reached'.tr(),
        isError: true,
      );
      return;
    }

    final settingsState = context.read<SettingsCubit>().state;
    final bool shouldCompressImages = settingsState.compressImages;

    try {
      await _attachmentHandler.pickAndProcessTaskAttachments(
        compressImages: shouldCompressImages,
        onFileProcessed: (Attachment attachment) {
          if (!mounted) return;
          setState(() {
            _attachments.add(attachment);
          });
          _checkChanges();
        },
        onFileSkipped: (fileName, maxMB) {
          if (!mounted) return;
          buildSnackbar(
            context,
            'attachments.file_too_large'.tr(
              namedArgs: {'name': fileName, 'size': '$maxMB'},
            ),
            isError: true,
          );
        },
      );
    } catch (e) {
      if (!mounted) return;
      buildSnackbar(
        context,
        'attachments.error_processing'.tr(),
        isError: true,
      );
    }
  }

  Future<void> _onRemoveAttachment(int index) async {
    if (index < 0 || index >= _attachments.length) return;

    final attachment = _attachments[index];

    if (attachment.fileUrl == null || attachment.fileUrl!.isEmpty) {
      if (attachment.localFilePath != null &&
          !attachment.localFilePath!.startsWith('http')) {
        await _attachmentHandler.deleteLocalFile(attachment.localFilePath);
      }

      setState(() {
        _attachments.removeAt(index);
      });
    } else {
      setState(() {
        _attachments[index] = attachment.copyWith(
          localFilePath: "a_file_removed",
        );
      });
    }

    _checkChanges();
  }

  Future<void> _onEditAttachment(int index, File editedFile) async {
    if (index < 0 || index >= _attachments.length) return;

    final oldAttachment = _attachments[index];

    String extension = p.extension(editedFile.path).toLowerCase();
    if (extension.isEmpty) {
      extension = p.extension(oldAttachment.localFilePath ?? '').toLowerCase();
    }
    if (extension.isEmpty) {
      extension = oldAttachment.mimeType == 'application/pdf' ? '.pdf' : '.jpg';
    }

    final bool isPdf = extension == '.pdf';
    final String prefix = isPdf ? "doc_edited" : "img_edited";

    final savedPath = await _saveFileToAppDir(
      editedFile,
      prefix: prefix,
      extensionOverride: extension,
    );

    final finalFile = File(savedPath);
    final newSizeBytes = await finalFile.length();
    final newFileName = p.basename(savedPath);

    setState(() {
      _attachments[index] = oldAttachment.copyWith(
        localFilePath: savedPath,
        sizeInBytes: newSizeBytes,
        name: newFileName,
        mimeType: isPdf
            ? 'application/pdf'
            : (lookupMimeType(savedPath) ?? oldAttachment.mimeType),
      );
    });

    _checkChanges();
  }

  Future<String> _saveFileToAppDir(
    File file, {
    required String prefix,
    String? extensionOverride,
  }) async {
    final appDir = await getApplicationDocumentsDirectory();

    final extension =
        extensionOverride ??
        (p.extension(file.path).isNotEmpty ? p.extension(file.path) : '.jpg');

    final fileName =
        '${prefix}_${DateTime.now().toUtc().millisecondsSinceEpoch}$extension';
    final savedPath = p.join(appDir.path, fileName);

    final savedFile = await file.copy(savedPath);
    return savedFile.path;
  }

  bool _isImageMime(Attachment attachment) {
    final mime = attachment.mimeType?.toLowerCase() ?? '';
    final path = (attachment.localFilePath ?? attachment.fileUrl ?? '')
        .toLowerCase()
        .split('?')
        .first;

    return mime.contains('image') ||
        path.endsWith('.jpg') ||
        path.endsWith('.jpeg') ||
        path.endsWith('.png') ||
        path.endsWith('.webp') ||
        path.endsWith('.heic');
  }

  void _onProcessTask() async {
    final isFormValid = _formKey.currentState!.validate();

    final settingsState = context.read<SettingsCubit>().state;

    final bool notificationsOn = settingsState.notificationsEnabled;

    final isTimeValid = !notificationsOn || _isReminderTimeValid();
    final isOffsetValid = !notificationsOn || _isOffsetValueWithinBounds();

    if (!isFormValid || !isTimeValid || !isOffsetValid) {
      FocusScope.of(context).unfocus();

      setState(() => _autovalidateMode = AutovalidateMode.always);

      if (!isTimeValid && context.mounted) {
        buildSnackbar(
          context,

          'reminder.validation_past_time'.tr(),

          isError: true,
        );
      } else if (!isOffsetValid && context.mounted) {
        buildSnackbar(
          context,
          'reminder.validation_exceeds_limit'.tr(),
          isError: true,
        );
      }

      return;
    }

    _formKey.currentState!.save();

    FocusScope.of(context).unfocus();

    for (final attachment in _attachments) {
      if (attachment.localFilePath == "a_file_removed") {
        final pathToDelete = attachment.fileUrl;
        if (pathToDelete != null &&
            pathToDelete.isNotEmpty &&
            !pathToDelete.startsWith('http')) {
          await _attachmentHandler.deleteLocalFile(pathToDelete);
        }
      }
    }

    final calculatedReminder = (notificationsOn && _isReminderEnabled)
        ? _calculateReminderDateTime()
        : null;

    final cleanDescription = _descriptionController.text.trim();

    final TaskModel taskToSave;

    if (_isEditMode && widget.task != null) {
      taskToSave = widget.task!.copyWith(
        title: _titleController.text.trim(),
        description: cleanDescription.isEmpty ? null : cleanDescription,
        isHighPriority: _isHighPriority,
        categoryIsarIds: _selectedCategoryIds.toList(),
        dueAt: _selectedDueDate,
        reminderAt: calculatedReminder,
        clearReminder: !_isReminderEnabled || calculatedReminder == null,
        subtasks: _subtasks,
        attachments: _attachments,
      );
    } else {
      taskToSave = TaskModel()
        ..title = _titleController.text.trim()
        ..description = cleanDescription.isEmpty ? null : cleanDescription
        ..isHighPriority = _isHighPriority
        ..categoryIsarIds = _selectedCategoryIds.toList()
        ..dueAt = _selectedDueDate
        ..reminderAt = calculatedReminder
        ..subtasks = _subtasks
        ..attachments = _attachments;
    }

    if (mounted) {
      await context.read<TaskFormCubit>().saveTask(
        taskToSave,
        notificationsEnabled: notificationsOn && _isReminderEnabled,
      );

      if (mounted) {
        setState(() => _isModified = false);
        context.read<TaskFormCubit>().updateModificationStatus(false);
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _titleController.removeListener(_checkChanges);
    _descriptionController.removeListener(_checkChanges);
    _titleController.dispose();
    _descriptionController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    _offsetController.dispose();
    _offsetFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool notificationsEnabled = context.select<SettingsCubit, bool>(
      (cubit) => cubit.state.notificationsEnabled,
    );
    final bool isNotificationOff = !notificationsEnabled;
    final bool isDescriptionEmpty = _descriptionController.text.trim().isEmpty;
    final sessionState = context.watch<SessionCubit>().state;
    if (sessionState is! SessionAuthenticated) return const SizedBox.shrink();
    final isGuest = sessionState.isGuest;
    final visibleAttachments = _attachments
        .where((att) => att.localFilePath != "a_file_removed")
        .toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: kHorizontalPadding),
      child: Column(
        children: [
          Expanded(
            child: Form(
              key: _formKey,
              autovalidateMode: _autovalidateMode,
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 16),
                        if (_isReadOnly) ...[
                          ReadOnlyBanner(task: widget.task),
                          const SizedBox(height: 16),
                        ],
                        TaskDetailsSection(
                          isReadOnly: _isReadOnly,
                          isDescriptionEmpty: isDescriptionEmpty,
                          isEditing: _isEditMode,
                          titleController: _titleController,
                          descriptionController: _descriptionController,
                        ),
                        if (!_isReadOnly || _selectedCategoryIds.isNotEmpty)
                          CategoriesSection(
                            selectedCategoryIds: _selectedCategoryIds,
                            isReadOnly: _isReadOnly,
                            onChanged: (updated) {
                              setState(() => _selectedCategoryIds = updated);
                              _checkChanges();
                            },
                          ),
                        if (!_isReadOnly || _selectedDueDate != null)
                          ReminderSection(
                            isReadOnly: _isReadOnly,
                            isNotificationOff: isNotificationOff,
                            selectedDueDate: _selectedDueDate,
                            isReminderEnabled: _isReminderEnabled,
                            dateController: _dateController,
                            timeController: _timeController,
                            offsetController: _offsetController,
                            offsetFocusNode: _offsetFocusNode,
                            selectedUnit: _selectedUnit,
                            reminderSummary: _getReminderSummary(),
                            isReminderTimeValid: _isReminderTimeValid(),
                            onPickDate: _pickDate,
                            onPickTime: _pickTime,
                            onReminderToggleChanged: _onReminderToggleChanged,
                            onUnitChanged: (val) {
                              if (val != null) {
                                setState(() => _selectedUnit = val);
                                _checkChanges();
                                FocusManager.instance.primaryFocus?.unfocus();
                              }
                            },
                          ),
                        PriorityAndStatusSection(
                          isReadOnly: _isReadOnly,
                          isHighPriority: _isHighPriority,
                          onPriorityChanged: (value) {
                            if (_isReadOnly) return;
                            setState(() => _isHighPriority = value);
                            _checkChanges();
                          },
                        ),
                      ],
                    ),
                  ),
                  SubtasksSection(
                    subtasks: _subtasks,
                    isReadOnly: _isReadOnly,
                    onShowSubtaskModal: (context, {existingSubtask}) =>
                        _showSubtaskModal(
                          context,
                          existingSubtask: existingSubtask,
                        ),
                    onStatusChanged: (index, isChecked) {
                      setState(() {
                        _subtasks[index] = _subtasks[index].copyWith(
                          isCompleted: isChecked ?? false,
                          editedAt: DateTime.now().toUtc(),
                        );
                        _sortSubtasks();
                      });
                      _checkChanges();
                    },
                    onDeleteSubtask: (index) {
                      setState(() => _subtasks.removeAt(index));
                      _checkChanges();
                    },
                  ),
                  if (!isGuest)
                    AttachmentsSection(
                      attachments: visibleAttachments,
                      isReadOnly: _isReadOnly,
                      onAddAttachment: _onAddAttachment,
                      onDeleteAttachment: _onRemoveAttachment,
                      onEditAttachment: _onEditAttachment,
                      onRecordSpeech: _onRecordSpeech,
                      isImageMime: _isImageMime,
                    ),
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),
                ],
              ),
            ),
          ),
          if (!_isReadOnly) ...[
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 24),
              child: CustomButton(
                title: _isEditMode
                    ? 'general.save_changes'.tr()
                    : 'tasks.add_task'.tr(),
                onPressed: (_isEditMode && !_isModified)
                    ? null
                    : _onProcessTask,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
