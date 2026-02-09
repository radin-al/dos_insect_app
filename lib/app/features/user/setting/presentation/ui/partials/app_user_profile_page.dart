// ignore_for_file: deprecated_member_use, use_build_context_synchronously, avoid_print
import 'dart:io';
import 'package:image_cropper/image_cropper.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:ripeness_detection_app/app/components/button/primary_button_widget.dart';
import 'package:ripeness_detection_app/app/components/gap/custom_gap_widget.dart';
import 'package:ripeness_detection_app/app/components/loading/loading_indicator.dart';
import 'package:ripeness_detection_app/app/components/toast/toast_widget.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';
import 'package:ripeness_detection_app/app/features/auth/domain/entities/app_user.dart';
import 'package:ripeness_detection_app/app/features/user/setting/presentation/bloc/user_account_bloc.dart';
import 'package:ripeness_detection_app/app/features/user/setting/presentation/widgets/custom_textfield_widget.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:toastification/toastification.dart';

class UserProfilePage extends StatefulWidget {
  final AppUser user;
  const UserProfilePage({
    super.key,
    required this.user,
  });

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController gradeLevelController = TextEditingController();
  final TextEditingController userGenderenderController = TextEditingController();
  final ImagePicker picker = ImagePicker();
  bool isLoading = true;

  String? selectedYearLevelUid;
  String? selectedGender;

@override
void initState() {
  super.initState();
  nameController.text = widget.user.name ?? '';
  emailController.text = widget.user.email;
}

  Future<File?> _cropImage(File imgFile) async {
    try {
      CroppedFile? croppedFile = await ImageCropper().cropImage(
        sourcePath: imgFile.path,
        compressQuality: 85,
        maxWidth: 1024,
        maxHeight: 1024,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Image',
            toolbarColor: Colors.deepOrange,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.square,
            lockAspectRatio: false,
            aspectRatioPresets: [
              CropAspectRatioPreset.square,
              CropAspectRatioPreset.ratio3x2,
              CropAspectRatioPreset.original,
              CropAspectRatioPresetCustom(),
            ],
          ),
          IOSUiSettings(
            title: 'Crop Image',
            aspectRatioLockEnabled: false,
            resetAspectRatioEnabled: true,
            aspectRatioPresets: [
              CropAspectRatioPreset.square,
              CropAspectRatioPreset.ratio3x2,
              CropAspectRatioPreset.original,
              CropAspectRatioPresetCustom(),
            ],
          ),
          WebUiSettings(context: context),
        ],
      );

      if (croppedFile != null) {
        return File(croppedFile.path);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<void> takePhoto(AppUser user) async {
    try {
      final pickedImage = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (pickedImage == null) {
        return;
      }

      if (!mounted) return;
      Navigator.of(context).pop();

      final croppedFile = await _cropImage(File(pickedImage.path));

      if (croppedFile == null) {
        if (!mounted) return;
        XToast.show(
          context: context,
          message: 'Image cropping cancelled',
          toastType: ToastificationType.info,
          color: Theme.of(context).colorScheme.primary,
        );
        return;
      }

      if (!mounted) return;

      // Convert File to XFile for the event
      final xFile = XFile(croppedFile.path);

      context.read<UserAccountBloc>().add(
        UpdateUserProfilePhotoEvent(user: user, image: xFile),
      );
    } catch (e) {
      if (!mounted) return;
      XToast.show(
        context: context,
        message: 'Failed to take photo: ${e.toString()}',
        toastType: ToastificationType.error,
        color: Theme.of(context).colorScheme.onError,
      );
    }
  }

  Future<void> uploadFromGallery(AppUser user) async {
    try {
      final pickedImage = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (pickedImage == null) {
        return;
      }

      if (!mounted) return;
      Navigator.of(context).pop();

      final croppedFile = await _cropImage(File(pickedImage.path));

      if (croppedFile == null) {
        if (!mounted) return;
        XToast.show(
          context: context,
          message: 'Image cropping cancelled',
          toastType: ToastificationType.info,
          color: Theme.of(context).colorScheme.primary,
        );
        return;
      }

      if (!mounted) return;

      final xFile = XFile(croppedFile.path);

      context.read<UserAccountBloc>().add(
        UpdateUserProfilePhotoEvent(user: user, image: xFile),
      );
    } catch (e) {
      if (!mounted) return;
      XToast.show(
        context: context,
        message: 'Failed to upload photo: ${e.toString()}',
        toastType: ToastificationType.error,
        color: Theme.of(context).colorScheme.onError,
      );
    }
  }

  void uploadProfilePhotoBottomSheet(AppUser user, BuildContext context) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Upload options'),
        actions: [
          CupertinoActionSheetAction(
            child: Text(
              'Take a photo',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            onPressed: () {
              takePhoto(user);
            },
          ),
          CupertinoActionSheetAction(
            child: Text(
              'Gallery',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            onPressed: () {
              uploadFromGallery(user);
            },
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Cancel',
            style: Theme.of(
              context,
            ).textTheme.bodySmall!.copyWith(color: AppConstant.DISABLED_COLOR),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    gradeLevelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<UserAccountBloc, UserAccountState>(
      listenWhen: (previous, current) => current is AccountActionState,
      listener: (context, state) {
        if (state is UserUpdatedState) {
          XToast.show(
            context: context,
            message: 'Profile updated',
            toastType: ToastificationType.success,
            color: Theme.of(context).colorScheme.primary,
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text('Edit Profile')),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstant.GAP_SMALL,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Container(
                          width: AppConstant.AVATAR_SIZE_LARGE,
                          height: AppConstant.AVATAR_SIZE_LARGE,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(1000),
                          ),
                          child: CachedNetworkImage(
                            imageUrl: widget.user.profilePhoto!,
                            imageBuilder: (context, imageProvider) =>
                                CircleAvatar(backgroundImage: imageProvider),
                            placeholder: (context, url) => XLoadingIndicator(),
                            errorWidget: (context, url, error) => Image.asset(
                              'lib/app/core/assets/images/default_profile.png',
                            ),
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            boxShadow: AppConstant.appShadow,
                            borderRadius: BorderRadius.circular(
                              AppConstant.BORDER_RADIUS_MAX,
                            ),
                          ),
                          child: CupertinoButton(
                            sizeStyle: CupertinoButtonSize.small,
                            padding: const EdgeInsets.all(
                              AppConstant.GAP_SMALL,
                            ),
                            color: Theme.of(context).colorScheme.onSecondary,
                            child: Icon(
                              CupertinoIcons.camera,
                              size: AppConstant.ICON_SIZE_SMALL,
                              color: Theme.of(context).colorScheme.onPrimary,
                            ),
                            onPressed: () {
                              uploadProfilePhotoBottomSheet(
                                widget.user,
                                context,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const XGap(gap: AppConstant.GAP_LARGE),
                Padding(
                  padding: const EdgeInsets.symmetric(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IgnorePointer(
                        child: XAccountTextField(
                          controller: nameController,
                          placeholder: 'Name',
                          // context: context,
                        ),
                      ),
                      const XGap(gap: AppConstant.GAP_SMALL),
                      Text(
                        'Grade Level',
                        style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          fontSize: 13,
                          color: AppConstant.DISABLED_COLOR,
                        ),
                      ),
                      const XGap(gap: AppConstant.GAP_LARGE),
                      BlocBuilder<UserAccountBloc, UserAccountState>(
                        builder: (context, state) {
                          return XButton(
                            label: 'Save changes',
                            isLoading: state is AccountLoadingState,
                            onTap: () {
                              context.read<UserAccountBloc>().add(
                                UpdateUserCredentialsEvent(
                                  user: AppUser(
                                    uid: widget.user.uid,
                                    email: emailController.text,
                                    name: nameController.text,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CropAspectRatioPresetCustom implements CropAspectRatioPresetData {
  @override
  (int, int)? get data => (2, 3);

  @override
  String get name => '2x3 (customized)';
}
