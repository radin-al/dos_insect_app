// ignore_for_file: deprecated_member_use, avoid_print
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dos_insect_app/app/components/button/back_button_widget.dart';
import 'package:dos_insect_app/app/components/button/primary_button_widget.dart';
import 'package:dos_insect_app/app/components/gap/custom_gap_widget.dart';
import 'package:dos_insect_app/app/components/loading/loading_indicator.dart';
import 'package:dos_insect_app/app/config/constant.dart';
import 'package:dos_insect_app/app/features/admin/account/presentation/widgets/custom_textfield_widget.dart';
import 'package:dos_insect_app/app/features/admin/user/presentation/bloc/admin_user_bloc.dart';
import 'package:dos_insect_app/app/features/auth/domain/entities/app_user.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AdminViewUserProfilePage extends StatefulWidget {
  final AppUser user;
  const AdminViewUserProfilePage({super.key, required this.user});

  @override
  State<AdminViewUserProfilePage> createState() =>
      _AdminViewUserProfilePageState();
}

class _AdminViewUserProfilePageState extends State<AdminViewUserProfilePage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  String? selectedYearLevelUid;
  String? selectedGender;

  @override
  void initState() {
    super.initState();
    init();
  }

  void init() {
    nameController.text = widget.user.name!;
    emailController.text = widget.user.email;
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    super.dispose();
  }

  Future<Future<dynamic>> deleteUserConfirmation(AppUser user) async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        contentPadding: EdgeInsets.all(AppConstant.EDGE_GAP),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_MEDIUM),
        ),
        backgroundColor: Theme.of(context).colorScheme.secondary,
        content: Padding(
          padding: const EdgeInsets.all(AppConstant.EDGE_GAP / 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Are you sure do you want to delete ${user.name}?',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const XGap(gap: AppConstant.GAP_LARGE),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  _buildButton(
                    'Cancel',
                    () => Navigator.pop(context),
                    Theme.of(context).textTheme.bodySmall!,
                    context,
                  ),
                  const XGap(gap: AppConstant.EDGE_GAP),
                  _buildButton(
                    'Yes, delete',
                    () {
                      context.read<AdminUserBloc>().add(
                        AdminDeleteUserAccountEvent(uid: user.uid),
                      );
                      Navigator.pop(context);
                    },
                    Theme.of(context).textTheme.bodySmall!.copyWith(
                      color: Theme.of(context).colorScheme.onError,
                    ),
                    context,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AdminUserBloc, AdminUserState>(
      listener: (context, state) {
        if (state is AdminUpdatedUserState) {
          if (!mounted) return;
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(nameController.text),
          leadingWidth: AppConstant.EDGE_GAP * 4,
          leading: const Padding(
            padding: EdgeInsets.only(left: AppConstant.EDGE_GAP),
            child: XBackButton(),
          ),
        ),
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
                    Container(
                      width: AppConstant.AVATAR_SIZE_LARGE,
                      height: AppConstant.AVATAR_SIZE_LARGE,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(1000),
                      ),
                      child: (widget.user.profilePhoto!.isNotEmpty)
                          ? CachedNetworkImage(
                              imageUrl: widget.user.profilePhoto!,
                              imageBuilder: (context, imageProvider) =>
                                  CircleAvatar(backgroundImage: imageProvider),
                              placeholder: (context, url) =>
                                  const XLoadingIndicator(),
                              errorWidget: (context, url, error) => Image.asset(
                                'lib/app/core/assets/images/default_profile.png',
                              ),
                            )
                          : Image.asset(
                              'lib/app/core/assets/images/default_profile.png',
                            ),
                    ),
                  ],
                ),
                const XGap(gap: AppConstant.GAP_LARGE),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    // horizontal: AppConstant.EDGE_GAP
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      XAccountTextField(
                        controller: nameController,
                        placeholder: 'Name',
                        isReadOnly: false,
                        // context: context,
                      ),
                      XAccountTextField(
                        controller: emailController,
                        placeholder: 'Email',
                        isReadOnly: false,
                      ),
                      const XGap(gap: AppConstant.GAP_LARGE),
                      BlocBuilder<AdminUserBloc, AdminUserState>(
                        builder: (context, state) {
                          return XButton(
                            label: 'Save Changes',
                            isLoading: state is AdminUpdatingUserState,
                            onTap: state is AdminUpdatingUserState
                                ? () {}
                                : () {
                                    context.read<AdminUserBloc>().add(
                                      AdminUpdateUserCredentialEvent(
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
                      const XGap(gap: AppConstant.GAP_LARGE),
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

  Widget _buildButton(
    String label,
    VoidCallback onTap,
    TextStyle labelTheme,
    BuildContext context,
  ) {
    return TextButton(
      onPressed: onTap,
      style: ButtonStyle(
        overlayColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.pressed)) {
            return Theme.of(context).colorScheme.secondary.withOpacity(0.5);
          }
          return null;
        }),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.zero,
        ), // Removes internal padding
        tapTargetSize:
            MaterialTapTargetSize.shrinkWrap, // Shrinks hit target area
        minimumSize: const WidgetStatePropertyAll(Size(0, 0)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              AppConstant.BORDER_RADIUS_SMALL,
            ),
          ),
        ),
      ),
      child: Text(label, style: labelTheme),
    );
  }
}
