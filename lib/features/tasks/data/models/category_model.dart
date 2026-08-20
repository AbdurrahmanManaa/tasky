import 'package:flutter/material.dart';
import 'package:isar_community/isar.dart';

part 'category_model.g.dart';

@collection
class CategoryModel {
  Id isarId = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String id;

  @Index()
  String? userId;

  late String name;

  late int colorValue;

  @Index()
  bool isPredefined = false;

  @Index()
  bool isDeleted = false;

  @Index()
  bool isSynced = false;

  @Index()
  late DateTime createdAt;

  @Index()
  late DateTime updatedAt;

  @Index()
  DateTime? lastUsedAt;

  CategoryModel();

  CategoryModel copyWith({
    Id? isarId,
    String? id,
    String? userId,
    String? name,
    int? colorValue,
    bool? isPredefined,
    bool? isDeleted,
    bool? isSynced,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastUsedAt,
  }) {
    return CategoryModel()
      ..isarId = isarId ?? this.isarId
      ..id = id ?? this.id
      ..userId = userId ?? this.userId
      ..name = name ?? this.name
      ..colorValue = colorValue ?? this.colorValue
      ..isPredefined = isPredefined ?? this.isPredefined
      ..isDeleted = isDeleted ?? this.isDeleted
      ..isSynced = isSynced ?? this.isSynced
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt
      ..lastUsedAt = lastUsedAt ?? this.lastUsedAt;
  }

  @ignore
  Color get color => Color(colorValue);

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel()
      ..id = json['id'] ?? ''
      ..userId = json['user_id']
      ..name = json['name'] ?? ''
      ..colorValue = json['color_value'] ?? 0xFFFFFFFF
      ..isPredefined = json['is_predefined'] ?? false
      ..isDeleted = json['is_deleted'] ?? false
      ..createdAt = DateTime.parse(json['created_at'])
      ..updatedAt = DateTime.parse(json['updated_at'])
      ..lastUsedAt = json['last_used_at'] != null
          ? DateTime.parse(json['last_used_at'])
          : null
      ..isSynced = json['is_synced'] ?? false;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'color_value': colorValue,
      'is_predefined': isPredefined,
      'is_deleted': isDeleted,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'last_used_at': lastUsedAt?.toIso8601String(),
    };
  }
}

final predefinedCategories = [
  {
    "id": "68abf210-b5da-4636-8788-f143abfd787b",
    "user_id": null,
    "is_synced": true,
    "name": "personal",
    "color_value": 0xFF2196F3,
    "is_predefined": true,
    "created_at": "2026-01-01T00:00:00Z",
    "updated_at": "2026-01-01T00:00:00Z",
  },
  {
    "id": "d50968d0-8536-47c9-8a9b-0290b0e6e76e",
    "user_id": null,
    "is_synced": true,
    "name": "work",
    "color_value": 0xFFE53935,
    "is_predefined": true,
    "created_at": "2026-01-01T00:00:00Z",
    "updated_at": "2026-01-01T00:00:00Z",
  },
  {
    "id": "21307f44-750d-4bc9-8860-d5e555cfd0f0",
    "user_id": null,
    "is_synced": true,
    "name": "education",
    "color_value": 0xFFFF9100,
    "is_predefined": true,
    "created_at": "2026-01-01T00:00:00Z",
    "updated_at": "2026-01-01T00:00:00Z",
  },
  {
    "id": "1dd5f7a9-bc83-4a58-83ba-0c730a04bb62",
    "user_id": null,
    "is_synced": true,
    "name": "health",
    "color_value": 0xFF4CAF50,
    "is_predefined": true,
    "created_at": "2026-01-01T00:00:00Z",
    "updated_at": "2026-01-01T00:00:00Z",
  },
  {
    "id": "3647502c-cdff-4e80-8a75-4bb6a0515663",
    "user_id": null,
    "is_synced": true,
    "name": "finance",
    "color_value": 0xFF9C27B0,
    "is_predefined": true,
    "created_at": "2026-01-01T00:00:00Z",
    "updated_at": "2026-01-01T00:00:00Z",
  },
  {
    "id": "10970d9d-b8d5-436d-8c5b-5e48ad4a8b03",
    "user_id": null,
    "is_synced": true,
    "name": "shopping",
    "color_value": 0xFFE91E63,
    "is_predefined": true,
    "created_at": "2026-01-01T00:00:00Z",
    "updated_at": "2026-01-01T00:00:00Z",
  },
];
