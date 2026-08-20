import 'package:isar_community/isar.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'user_model.g.dart';

@collection
class UserModel {
  Id isarId = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String id;

  late String name;
  String? email;
  String? photoUrl;
  String? localImagePath;
  String? motivationQuote;
  late DateTime createdAt;
  late DateTime updatedAt;
  @Index()
  bool isSynced = false;

  UserModel();

  UserModel copyWith({
    Id? isarId,
    String? id,
    String? name,
    String? email,
    String? photoUrl,
    String? localImagePath,
    String? motivationQuote,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isSynced,
  }) {
    return UserModel()
      ..isarId = isarId ?? this.isarId
      ..id = id ?? this.id
      ..name = name ?? this.name
      ..email = email ?? this.email
      ..photoUrl = photoUrl ?? this.photoUrl
      ..localImagePath = localImagePath ?? this.localImagePath
      ..motivationQuote = motivationQuote ?? this.motivationQuote
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt
      ..isSynced = isSynced ?? this.isSynced;
  }

  factory UserModel.fromSupabaseUser(User user) {
    final metadata = user.userMetadata ?? {};

    return UserModel()
      ..id = user.id
      ..email = user.email
      ..photoUrl = metadata['photo_url']
      ..name = metadata['name'] ?? 'Guest'
      ..motivationQuote =
          metadata['motivation_quote'] ?? 'Let\'s create something great!'
      ..createdAt = DateTime.tryParse(user.createdAt) ?? DateTime.now().toUtc()
      ..updatedAt =
          DateTime.tryParse(user.updatedAt ?? '') ?? DateTime.now().toUtc()
      ..isSynced = true;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'photo_url': photoUrl,
      'motivation_quote': motivationQuote,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel()
      ..id = json['id'] ?? ''
      ..name = json['name'] ?? 'Guest'
      ..email = json['email']
      ..photoUrl = json['photo_url']
      ..motivationQuote = json['motivation_quote']
      ..createdAt = DateTime.parse(json['created_at'])
      ..updatedAt = DateTime.parse(json['updated_at'])
      ..isSynced = true;
  }
}
