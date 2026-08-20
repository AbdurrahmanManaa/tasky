import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_advanced_avatar/flutter_advanced_avatar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tasky/core/helpers/build_confirmation_dialog.dart';
import 'package:tasky/core/helpers/build_modal_bottom_sheet.dart';
import 'package:tasky/core/helpers/build_snackbar.dart';
import 'package:tasky/core/helpers/attachment_handler.dart';
import 'package:tasky/core/utils/app_assets.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/core/presentation/view_model/session_cubit/session_cubit.dart';
import 'package:tasky/core/widgets/user_avatar.dart';
import 'package:tasky/features/settings/presentation/view_model/profile_cubit/profile_cubit.dart';
import 'package:tasky/features/tasks/data/models/task_model.dart';
import 'package:tasky/features/tasks/presentation/views/widgets/attachment_viewer.dart';

class IndependentUserAvatar extends StatelessWidget {
  const IndependentUserAvatar({super.key});

  bool _hasValidAvatar(dynamic user) {
    final hasRemoteImage = user.photoUrl != null && user.photoUrl!.isNotEmpty;
    final hasLocalImage =
        user.localImagePath != null &&
        user.localImagePath!.isNotEmpty &&
        user.localImagePath != "p_image_removed";

    return hasRemoteImage || hasLocalImage;
  }

  @override
  Widget build(BuildContext context) {
    final sessionState = context.watch<SessionCubit>().state;
    if (sessionState is! SessionAuthenticated) return const SizedBox.shrink();

    final user = sessionState.user;
    final bool hasAvatar = _hasValidAvatar(user);

    return BlocConsumer<ProfileCubit, ProfileState>(
      listener: (context, state) {
        if (state is ProfileUpdated && state.isAvatarOnly) {
          buildSnackbar(context, 'messages.profile_picture_updated'.tr());
        } else if (state is ProfileError) {
          buildSnackbar(context, state.message, isError: true);
        }
      },
      builder: (context, state) {
        return Center(
          child: SizedBox(
            width: 150,
            height: 150,
            child: Stack(
              children: [
                UserAvatar(
                  size: 150,
                  user: user,
                  children: [
                    AlignCircular(
                      alignment: Alignment.bottomRight,
                      child: Container(
                        width: 35,
                        height: 35,
                        padding: const EdgeInsets.all(8),
                        decoration: ShapeDecoration(
                          color: context.color.surface,
                          shape: const CircleBorder(),
                        ),
                        child: SvgPicture.asset(
                          AppAssets.imagesCamera,
                          colorFilter: ColorFilter.mode(
                            context.color.iconPrimary,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Positioned.fill(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () async {
                        buildModalBottomSheet(
                          context: context,
                          builder: (sheetContext) {
                            return Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (hasAvatar)
                                    ListTile(
                                      leading: Icon(
                                        Icons.visibility_outlined,
                                        color: context.color.iconPrimary,
                                      ),
                                      title: Text(
                                        'profile.view_photo'.tr(),
                                        style: TextStyle(
                                          color: context.color.textPrimary,
                                        ),
                                      ),
                                      onTap: () {
                                        Navigator.pop(sheetContext);
                                        AttachmentViewer.openAttachment(
                                          context,
                                          Attachment(
                                            id: user.id,
                                            localFilePath: user.localImagePath,
                                            fileUrl: user.photoUrl,
                                            mimeType: 'image/jpeg',
                                          ),
                                          isEditable: true,
                                          onEdited: (editedFile) async {
                                            await context
                                                .read<ProfileCubit>()
                                                .updateProfile(
                                                  newImageFile: editedFile,
                                                );
                                          },
                                        );
                                      },
                                    ),
                                  ListTile(
                                    onTap: () async {
                                      Navigator.pop(sheetContext);
                                      final path = await AttachmentHandler()
                                          .pickAndProcessAvatar(
                                            user.id,
                                            ImageSource.gallery,
                                            null,
                                          );
                                      if (path != null && context.mounted) {
                                        await context
                                            .read<ProfileCubit>()
                                            .updateProfile(
                                              newImageFile: File(path),
                                            );
                                      }
                                    },
                                    leading: Icon(
                                      Icons.image_outlined,
                                      color: context.color.iconPrimary,
                                    ),
                                    title: Text(
                                      'profile.pick_image'.tr(),
                                      style: TextStyle(
                                        color: context.color.textPrimary,
                                      ),
                                    ),
                                  ),
                                  ListTile(
                                    onTap: () async {
                                      Navigator.pop(sheetContext);

                                      final path = await AttachmentHandler()
                                          .pickAndProcessAvatar(
                                            user.id,
                                            ImageSource.camera,
                                            null,
                                          );
                                      if (path != null && context.mounted) {
                                        await context
                                            .read<ProfileCubit>()
                                            .updateProfile(
                                              newImageFile: File(path),
                                            );
                                      }
                                    },
                                    leading: Icon(
                                      Icons.camera_alt_outlined,
                                      color: context.color.iconPrimary,
                                    ),
                                    title: Text(
                                      'profile.take_photo'.tr(),
                                      style: TextStyle(
                                        color: context.color.textPrimary,
                                      ),
                                    ),
                                  ),
                                  if (hasAvatar)
                                    ListTile(
                                      onTap: () async {
                                        Navigator.pop(sheetContext);

                                        var result = await buildConfirmationDialog(
                                          context: context,
                                          title:
                                              'confirmDialog.delete_image_title'
                                                  .tr(),
                                          content:
                                              'confirmDialog.delete_image_confirm'
                                                  .tr(),
                                          cancelText: 'general.cancel'.tr(),
                                          confirmText: 'general.delete'.tr(),
                                        );
                                        if (result == true && context.mounted) {
                                          context
                                              .read<ProfileCubit>()
                                              .removeProfileImage();
                                        }
                                      },
                                      leading: Icon(
                                        Icons.delete_outlined,
                                        color: context.color.iconPrimary,
                                      ),
                                      title: Text(
                                        'general.delete'.tr(),
                                        style: TextStyle(
                                          color: context.color.textPrimary,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
