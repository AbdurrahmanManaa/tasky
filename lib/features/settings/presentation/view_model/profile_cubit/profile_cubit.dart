import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/services/isar_service.dart';
import 'package:tasky/core/services/work_manager_service.dart';
import 'package:tasky/features/auth/data/models/user_model.dart';

part 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this.isarService) : super(ProfileInitial());
  final IsarService isarService;

  bool _isFormModified = false;
  bool get isFormModified => _isFormModified;

  void updateModificationStatus(bool modified) {
    if (_isFormModified != modified) {
      _isFormModified = modified;
      emit(ProfileFormModifiedStatus(isModified: modified));
    }
  }

  Future<void> updateProfile({
    String? newName,
    String? newMotivationQuote,
    File? newImageFile,
  }) async {
    final bool isAvatarOnly =
        (newName == null && newMotivationQuote == null && newImageFile != null);

    try {
      final currentUser = await isarService.getLocalUser();
      if (currentUser == null) {
        throw Exception("User session not found locally.");
      }

      if (newName != null) currentUser.name = newName;
      if (newMotivationQuote != null) {
        currentUser.motivationQuote = newMotivationQuote;
      }
      if (newImageFile != null) currentUser.localImagePath = newImageFile.path;

      currentUser.isSynced = false;

      await isarService.saveUser(currentUser);

      SyncService.performImmediatePush();

      _isFormModified = false;

      emit(ProfileUpdated(currentUser, isAvatarOnly: isAvatarOnly));
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  Future<void> removeProfileImage() async {
    try {
      final currentUser = await isarService.getLocalUser();
      if (currentUser == null) {
        throw Exception("User session not found locally.");
      }

      currentUser.photoUrl = null;
      currentUser.localImagePath = "p_image_removed";
      currentUser.isSynced = false;

      await isarService.saveUser(currentUser);

      SyncService.performImmediatePush();

      _isFormModified = false;

      emit(ProfileUpdated(currentUser, isAvatarOnly: true));
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }
}
