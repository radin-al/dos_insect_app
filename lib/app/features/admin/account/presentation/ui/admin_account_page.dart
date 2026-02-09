// ignore_for_file: deprecated_member_use
import 'package:cached_network_image/cached_network_image.dart';
import 'package:ripeness_detection_app/app/components/gap/custom_gap_widget.dart';
import 'package:ripeness_detection_app/app/components/loading/loading_indicator.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';
import 'package:ripeness_detection_app/app/features/admin/account/presentation/bloc/admin_account_bloc.dart';
import 'package:ripeness_detection_app/app/features/admin/account/presentation/ui/partials/app_admin_profile_page.dart';
import 'package:ripeness_detection_app/app/features/admin/account/presentation/ui/partials/app_admin_verify_page.dart';
import 'package:ripeness_detection_app/app/features/admin/account/presentation/ui/partials/app_settings_page.dart';
import 'package:ripeness_detection_app/app/features/admin/account/presentation/ui/partials/app_theme_setting_page.dart';
import 'package:ripeness_detection_app/app/features/admin/account/presentation/ui/partials/logout.dart';
import 'package:ripeness_detection_app/app/features/admin/account/presentation/widgets/custom_list_tile_widget.dart';
import 'package:ripeness_detection_app/app/components/modal_button_widget.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons/lucide_icons.dart';

class AdminAccountPage extends StatefulWidget {
  const AdminAccountPage({super.key});

  @override
  State<AdminAccountPage> createState() => _AdminAccountPageState();
}

class _AdminAccountPageState extends State<AdminAccountPage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<AdminAccountBloc>().add(AccountInitial());
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    super.dispose();
  }

  Future<dynamic> logoutModal() {
    return showDialog(
      context: context,
      builder: (dialogContext) => Builder(
        builder: (context) {
          return AlertDialog(
            contentPadding: const EdgeInsets.all(AppConstant.EDGE_GAP),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                AppConstant.BORDER_RADIUS_MEDIUM,
              ),
            ),
            backgroundColor: Theme.of(context).colorScheme.secondary,
            content: Padding(
              padding: const EdgeInsets.all(AppConstant.EDGE_GAP / 2),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Log out of your account?',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const XGap(gap: AppConstant.EDGE_GAP * 2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      XModalButton(
                        label: 'Cancel',
                        onTap: () => Navigator.pop(context),
                        labelTheme: Theme.of(context).textTheme.bodySmall!,
                      ),
                      const XGap(gap: AppConstant.EDGE_GAP),
                      XModalButton(
                        label: 'Log out',
                        onTap: () {
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (context) =>
                                  const LogoutAdminAccountPage(),
                            ),
                            (route) => false,
                          );
                        },
                        // onTap: () =>
                        //     context.read<AuthBloc>().add(LogoutEvent()),
                        labelTheme: Theme.of(context).textTheme.bodySmall!
                            .copyWith(
                              color: Theme.of(context).colorScheme.onError,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BlocConsumer<AdminAccountBloc, AdminAccountState>(
      listenWhen: (previous, current) => current is AccountActionState,
      buildWhen: (context, current) => current is! AccountActionState,
      listener: (context, state) {
        if (state is NavigateToThemeSettingPageState) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AdminThemeSettingPage()),
          );
        } else if (state is NavigateToUserProfilePageState) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AdminProfilePage()),
          );
        } else if (state is NavigateToChangePasswordPageState) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AdminVerifyPasswordPage(user: state.user),
            ),
          );
        } else if (state is LogoutAdminAccountState) {
          logoutModal();
        } else if (state is NavigateToSettingsPageState) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AdminSettingsPage()),
          );
        }
      },
      builder: (context, state) {
        if (state is AccountLoadingState) {
          return const Center(child: XLoadingIndicator());
        } else if (state is AccountLoadedState) {
          final user = state.user;
          return Scaffold(
            appBar: AppBar(title: Text('Account')),
            body: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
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
                        child:
                            (user.profilePhoto != null &&
                                user.profilePhoto!.isNotEmpty)
                            ? CachedNetworkImage(
                                imageUrl: user.profilePhoto!,
                                imageBuilder: (context, imageProvider) =>
                                    CircleAvatar(
                                      backgroundColor: Theme.of(context).colorScheme.secondary,
                                      backgroundImage: imageProvider,
                                    ),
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
                  const XGap(gap: AppConstant.EDGE_GAP),
                  Text(
                    user.name ?? 'No name',
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const XGap(),
                  Text(
                    user.email,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const XGap(gap: AppConstant.GAP_LARGE),
                  Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: AppConstant.GAP_SMALL,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppConstant.EDGE_GAP),
                      color: Theme.of(context).colorScheme.secondary,
                      boxShadow: AppConstant.appShadow,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // USER PROFILE
                        XListTile(
                          label: 'Personal Information',
                          icon: LucideIcons.user2,
                          onTap: () {
                            context.read<AdminAccountBloc>().add(
                              NavigateToUserProfileEvent(user: user),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const XGap(gap: AppConstant.GAP_SMALL),
                  Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: AppConstant.GAP_SMALL,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppConstant.EDGE_GAP),
                      color: Theme.of(context).colorScheme.secondary,
                      boxShadow: AppConstant.appShadow,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // LOG OUT ACCOUNT
                        XListTile(
                          label: 'Settings',
                          icon: CupertinoIcons.settings,
                          onTap: () {
                            context.read<AdminAccountBloc>().add(
                              NavigateToSettingsEvent(),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const XGap(gap: AppConstant.GAP_SMALL),
                  Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: AppConstant.GAP_SMALL,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppConstant.EDGE_GAP),
                      color: Theme.of(context).colorScheme.secondary,
                      boxShadow: AppConstant.appShadow,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // LOG OUT ACCOUNT
                        XListTile(
                          label: 'Log out',
                          icon: CupertinoIcons.arrow_right_square,
                          onTap: () {
                            context.read<AdminAccountBloc>().add(
                              LogoutAdminAccountEvent(),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const XGap(gap: AppConstant.GAP_LARGE),
                ],
              ),
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}
