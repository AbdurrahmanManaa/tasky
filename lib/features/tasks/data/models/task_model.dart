import 'package:isar_community/isar.dart';
import 'package:tasky/core/data/models/prepared_attachment.dart';
import 'package:uuid/uuid.dart';

part 'task_model.g.dart';

@collection
class TaskModel {
  Id isarId = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String id;

  @Index()
  late String userId;

  @Index(type: IndexType.value, caseSensitive: false)
  late String title;

  String? description;

  @Index()
  bool isHighPriority = false;

  @Index()
  bool isCompleted = false;

  @Index()
  bool isTrashed = false;

  @Index()
  bool isDeleted = false;

  @Index()
  bool isSynced = false;

  @Index()
  late DateTime createdAt;

  @Index()
  late DateTime updatedAt;

  @Index()
  DateTime? trashedAt;

  @Index()
  DateTime? dueAt;

  @Index()
  DateTime? reminderAt;

  List<int> categoryIsarIds = [];

  List<String> categoryIds = [];

  List<Subtask> subtasks = [];

  List<Attachment> attachments = [];

  @ignore
  bool get isOverdue {
    if (isCompleted) return false;

    final targetTime = reminderAt ?? dueAt;
    if (targetTime == null) return false;

    return targetTime.isBefore(DateTime.now().toUtc());
  }

  @ignore
  bool get isExpiredCompleted {
    if (!isCompleted || isTrashed || isDeleted) return false;
    return DateTime.now().toUtc().difference(updatedAt).inDays >= 7;
  }

  @ignore
  bool get isExpiredTrash {
    if (!isTrashed || trashedAt == null || isDeleted) return false;
    return DateTime.now().toUtc().difference(trashedAt!).inDays >= 30;
  }

  @ignore
  int? get completedRemainingDays {
    if (!isCompleted || isTrashed || isDeleted) return null;

    final daysCompleted = DateTime.now().toUtc().difference(updatedAt).inDays;
    final remaining = 7 - daysCompleted;

    return (remaining <= 2 && remaining > 0) ? remaining : null;
  }

  @ignore
  int? get trashRemainingDays {
    if (!isTrashed || trashedAt == null || isDeleted) return null;

    final daysInTrash = DateTime.now().toUtc().difference(trashedAt!).inDays;
    final remaining = 30 - daysInTrash;

    return (remaining <= 5 && remaining > 0) ? remaining : null;
  }

  TaskModel();

  TaskModel copyWith({
    Id? isarId,
    String? id,
    String? userId,
    String? title,
    String? description,
    bool? isHighPriority,
    bool? isCompleted,
    bool? isTrashed,
    bool? isDeleted,
    bool? isSynced,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? trashedAt,
    DateTime? dueAt,
    DateTime? reminderAt,
    bool clearReminder = false,
    List<int>? categoryIsarIds,
    List<String>? categoryIds,
    List<Subtask>? subtasks,
    List<Attachment>? attachments,
  }) {
    return TaskModel()
      ..isarId = isarId ?? this.isarId
      ..id = id ?? this.id
      ..userId = userId ?? this.userId
      ..title = title ?? this.title
      ..description = description ?? this.description
      ..isHighPriority = isHighPriority ?? this.isHighPriority
      ..isCompleted = isCompleted ?? this.isCompleted
      ..isTrashed = isTrashed ?? this.isTrashed
      ..isDeleted = isDeleted ?? this.isDeleted
      ..isSynced = isSynced ?? this.isSynced
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt
      ..trashedAt = trashedAt ?? this.trashedAt
      ..dueAt = dueAt ?? this.dueAt
      ..reminderAt = clearReminder ? null : (reminderAt ?? this.reminderAt)
      ..categoryIsarIds =
          categoryIsarIds ?? List<int>.from(this.categoryIsarIds)
      ..categoryIds = categoryIds ?? List<String>.from(this.categoryIds)
      ..subtasks = subtasks ?? this.subtasks.map((e) => e.copyWith()).toList()
      ..attachments =
          attachments ?? this.attachments.map((e) => e.copyWith()).toList();
  }

  TaskModel duplicate() {
    String newTitle = title;
    const copyLabel = '(copy)';

    final escapedLabel = RegExp.escape(copyLabel);

    final labelPattern = RegExp(
      r'^(.*?)(?:\s+' + escapedLabel + r'(?:\s+(\d+))?)?$',
    );
    final match = labelPattern.firstMatch(title);

    if (match != null) {
      final baseTitle = match.group(1) ?? title;
      final numberGroup = match.group(2);

      if (title == baseTitle) {
        newTitle = '$title $copyLabel';
      } else if (numberGroup == null) {
        newTitle = '$baseTitle $copyLabel 2';
      } else {
        final nextNumber = int.parse(numberGroup) + 1;
        newTitle = '$baseTitle $copyLabel $nextNumber';
      }
    }

    return TaskModel()
      ..id = const Uuid().v4()
      ..userId = userId
      ..title = newTitle
      ..description = description
      ..isHighPriority = isHighPriority
      ..isCompleted = false
      ..isTrashed = false
      ..isDeleted = false
      ..isSynced = false
      ..createdAt = DateTime.now().toUtc()
      ..updatedAt = DateTime.now().toUtc()
      ..trashedAt = null
      ..dueAt = null
      ..reminderAt = null
      ..categoryIsarIds = List<int>.from(categoryIsarIds)
      ..categoryIds = List<String>.from(categoryIds)
      ..subtasks = subtasks
          .map((s) => s.copyWith(id: const Uuid().v4(), isCompleted: false))
          .toList()
      ..attachments = attachments
          .map((a) => a.copyWith(id: const Uuid().v4()))
          .toList();
  }

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel()
      ..id = json['id'] ?? ''
      ..userId = json['user_id'] ?? ''
      ..title = json['title'] ?? ''
      ..description = json['description']
      ..isHighPriority = json['is_high_priority'] ?? false
      ..isCompleted = json['is_completed'] ?? false
      ..isTrashed = json['is_trashed'] ?? false
      ..isDeleted = json['is_deleted'] ?? false
      ..createdAt = DateTime.parse(json['created_at'])
      ..updatedAt = DateTime.parse(json['updated_at'])
      ..trashedAt = json['trashed_at'] != null
          ? DateTime.parse(json['trashed_at'])
          : null
      ..dueAt = json['due_at'] != null ? DateTime.parse(json['due_at']) : null
      ..reminderAt = json['reminder_at'] != null
          ? DateTime.parse(json['reminder_at'])
          : null
      ..categoryIds = json['category_ids'] != null
          ? List<String>.from(json['category_ids'])
          : []
      ..subtasks = json['subtasks'] != null
          ? (json['subtasks'] as List).map((s) => Subtask.fromJson(s)).toList()
          : []
      ..attachments = json['attachments'] != null
          ? (json['attachments'] as List)
                .map((a) => Attachment.fromJson(a))
                .toList()
          : []
      ..isSynced = true;
  }

  Map<String, dynamic> toJson() {
    final synchronizedCategoryIds = categoryIsarIds.isEmpty
        ? <String>[]
        : categoryIds;

    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'description': description,
      'is_high_priority': isHighPriority,
      'is_completed': isCompleted,
      'is_trashed': isTrashed,
      'is_deleted': isDeleted,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'trashed_at': trashedAt?.toIso8601String(),
      'due_at': dueAt?.toIso8601String(),
      'reminder_at': reminderAt?.toIso8601String(),
      'category_ids': synchronizedCategoryIds,
      'subtasks': subtasks.map((s) => s.toJson()).toList(),
      'attachments': attachments.map((a) => a.toJson()).toList(),
    };
  }
}

@embedded
class Subtask {
  String? id;
  String? title;
  bool isCompleted;
  DateTime? createdAt;
  DateTime? editedAt;

  Subtask({
    this.id,
    this.title,
    this.isCompleted = false,
    this.createdAt,
    this.editedAt,
  });

  Subtask copyWith({
    String? id,
    String? title,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? editedAt,
  }) {
    return Subtask(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      editedAt: editedAt ?? this.editedAt,
    );
  }

  factory Subtask.fromJson(Map<String, dynamic> json) {
    return Subtask(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      isCompleted: json['is_completed'] ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      editedAt: json['edited_at'] != null
          ? DateTime.parse(json['edited_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'is_completed': isCompleted,
      'created_at': createdAt?.toIso8601String(),
      'edited_at': editedAt?.toIso8601String(),
    };
  }
}

@embedded
class Attachment {
  String? id;
  String? name;
  String? mimeType;
  int? sizeInBytes;
  String? localFilePath;
  String? fileUrl;
  DateTime? uploadedAt;

  Attachment({
    this.id,
    this.name,
    this.mimeType,
    this.sizeInBytes,
    this.localFilePath,
    this.fileUrl,
    this.uploadedAt,
  });

  Attachment copyWith({
    String? id,
    String? name,
    String? mimeType,
    int? sizeInBytes,
    String? localFilePath,
    String? fileUrl,
    DateTime? uploadedAt,
  }) {
    return Attachment(
      id: id ?? this.id,
      name: name ?? this.name,
      mimeType: mimeType ?? this.mimeType,
      sizeInBytes: sizeInBytes ?? this.sizeInBytes,
      localFilePath: localFilePath ?? this.localFilePath,
      fileUrl: fileUrl ?? this.fileUrl,
      uploadedAt: uploadedAt ?? this.uploadedAt,
    );
  }

  factory Attachment.fromPrepared(PreparedAttachment prepared) {
    return Attachment(
      id: const Uuid().v4(),
      name: prepared.fileName,
      mimeType: prepared.mimeType,
      sizeInBytes: prepared.fileSizeBytes,
      localFilePath: prepared.localFilePath,
      uploadedAt: DateTime.now().toUtc(),
    );
  }

  factory Attachment.fromJson(Map<String, dynamic> json) {
    return Attachment(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      mimeType: json['mime_type'],
      sizeInBytes: json['size_in_bytes'],
      fileUrl: json['file_url'],
      uploadedAt: json['uploaded_at'] != null
          ? DateTime.parse(json['uploaded_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'mime_type': mimeType,
      'size_in_bytes': sizeInBytes,
      'file_url': fileUrl,
      'uploaded_at': uploadedAt?.toIso8601String(),
    };
  }
}
