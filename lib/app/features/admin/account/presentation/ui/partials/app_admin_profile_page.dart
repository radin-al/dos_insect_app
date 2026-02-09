// ignore_for_file: deprecated_member_use
import 'package:cached_network_image/cached_network_image.dart';
import 'package:ripeness_detection_app/app/components/button/back_button_widget.dart';
import 'package:ripeness_detection_app/app/components/button/primary_button_widget.dart';
import 'package:ripeness_detection_app/app/components/gap/custom_gap_widget.dart';
import 'package:ripeness_detection_app/app/components/loading/loading_indicator.dart';
import 'package:ripeness_detection_app/app/components/toast/toast_widget.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';
import 'package:ripeness_detection_app/app/features/admin/account/presentation/bloc/admin_account_bloc.dart';
import 'package:ripeness_detection_app/app/features/admin/account/presentation/widgets/custom_textfield_widget.dart';
import 'package:ripeness_detection_app/app/features/auth/domain/entities/app_user.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:toastification/toastification.dart';

class AdminProfilePage extends StatefulWidget {
  const AdminProfilePage({super.key});

  @override
  State<AdminProfilePage> createState() => _AdminProfilePageState();
}

class _AdminProfilePageState extends State<AdminProfilePage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final ImagePicker picker = ImagePicker();

  @override
  void initState() {
    super.initState();
  }

  Future<void> takePhoto(AppUser user) async {
    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );

      if (image == null || !mounted) return;

      context.read<AdminAccountBloc>().add(
        UpdateUserProfilePhotoEvent(user: user, image: image),
      );
    } catch (e) {
      if (!mounted) return;
      XToast.show(
        context: context,
        message: e.toString(),
        toastType: ToastificationType.error,
        color: Theme.of(context).colorScheme.onError,
      );
    }
  }

  Future<void> uploadFromGallery(AppUser user) async {
    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );

      if (image == null || !mounted) return;

      context.read<AdminAccountBloc>().add(
        UpdateUserProfilePhotoEvent(user: user, image: image),
      );
    } catch (e) {
      if (!mounted) return;
      XToast.show(
        context: context,
        message: e.toString(),
        toastType: ToastificationType.error,
        color: Theme.of(context).colorScheme.onError,
      );
    }
  }

  void uploadProfilePhotoBottomSheet(AppUser user, BuildContext context) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: Text('Upload options'),
        actions: [
          CupertinoActionSheetAction(
            child: Text(
              'Take a photo',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            onPressed: () {
              takePhoto(user);
              Navigator.pop(context);
            },
          ),
          CupertinoActionSheetAction(
            child: Text(
              'Gallery',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            onPressed: () {
              uploadFromGallery(user);
              Navigator.pop(context);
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AdminAccountBloc, AdminAccountState>(
      listenWhen: (previous, current) => current is AccountActionState,
      buildWhen: (context, current) => current is! AccountActionState,
      listener: (context, state) {
        if (state is AdminUpdatedState) {
          XToast.show(
            context: context,
            message: 'Profile updated',
            toastType: ToastificationType.success,
            color: Theme.of(context).colorScheme.primary,
          );
        }
      },
      builder: (context, state) {
        if (state is AccountLoadedState) {
          final user = state.user;
          nameController.text = user.name!;
          emailController.text = user.email;
          return Scaffold(
            appBar: AppBar(title: Text('Account'), leading: Padding(
          padding: const EdgeInsets.only(left: AppConstant.GAP_SMALL),
          child: XBackButton(),
        ),),
            body: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstant.EDGE_GAP,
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
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  width: AppConstant.AVATAR_SIZE_LARGE,
                                  height: AppConstant.AVATAR_SIZE_LARGE,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(1000),
                                  ),
                                  child: CachedNetworkImage(
                                    imageUrl: user.profilePhoto!,
                                    imageBuilder: (context, imageProvider) =>
                                        CircleAvatar(
                                          backgroundColor: Theme.of(context).colorScheme.secondary,
                                          backgroundImage: imageProvider,
                                        ),
                                    placeholder: (context, url) =>
                                        XLoadingIndicator(),
                                    errorWidget: (context, url, error) =>
                                        Image.asset(
                                          'lib/app/core/assets/images/default_profile.png',
                                        ),
                                  ),
                                ),
                                CupertinoButton(
                                  child: Icon(
                                    CupertinoIcons.camera_fill,
                                    size: AppConstant.ICON_LARGE,
                                    color: AppConstant.COLOR_WHITE,
                                  ),
                                  onPressed: () {
                                    uploadProfilePhotoBottomSheet(
                                      user,
                                      context,
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                        const XGap(gap: AppConstant.GAP_LARGE),
                        Column(
                          children: [
                            XAccountTextField(
                              controller: nameController,
                              placeholder: 'Name',
                              isReadOnly: false,
                              // context: context,
                            ),
                            const XGap(gap: AppConstant.GAP_LARGE),
                            XButton(
                              label: 'Save changes',
                              isLoading: state is AccountLoadingState,
                              onTap: () {
                                context.read<AdminAccountBloc>().add(
                                  UpdateUserCredentialsEvent(
                                    user: AppUser(
                                      uid: user.uid,
                                      email: emailController.text,
                                      name: nameController.text,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}
