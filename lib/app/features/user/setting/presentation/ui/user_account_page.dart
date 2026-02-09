// ignore_for_file: deprecated_member_use
import 'package:cached_network_image/cached_network_image.dart';
import 'package:ripeness_detection_app/app/components/gap/custom_gap_widget.dart';
import 'package:ripeness_detection_app/app/components/loading/loading_indicator.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';
import 'package:ripeness_detection_app/app/features/user/setting/presentation/bloc/user_account_bloc.dart';
import 'package:ripeness_detection_app/app/features/user/setting/presentation/ui/partials/app_theme_setting_page.dart';
import 'package:ripeness_detection_app/app/features/user/setting/presentation/ui/partials/app_user_profile_page.dart';
import 'package:ripeness_detection_app/app/features/user/setting/presentation/ui/partials/app_user_verify_page.dart';
import 'package:ripeness_detection_app/app/features/user/setting/presentation/ui/partials/logout.dart';
import 'package:ripeness_detection_app/app/features/user/setting/presentation/widgets/custom_list_tile_widget.dart';
import 'package:ripeness_detection_app/app/features/user/setting/presentation/widgets/icon_widget.dart';
import 'package:ripeness_detection_app/app/features/user/setting/presentation/widgets/modal_button_widget.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons/lucide_icons.dart';

class UserAccountPage extends StatefulWidget {
  const UserAccountPage({super.key});

  @override
  State<UserAccountPage> createState() => _UserAccountPageState();
}

class _UserAccountPageState extends State<UserAccountPage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<UserAccountBloc>().add(AccountInitial());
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
                              builder: (context) => const LogoutAccountPage(),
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
    return BlocConsumer<UserAccountBloc, UserAccountState>(
      listenWhen: (previous, current) => current is AccountActionState,
      buildWhen: (context, current) => current is! AccountActionState,
      listener: (context, state) {
        if (state is NavigateToThemeSettingPageState) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AppThemeSettingPage()),
          );
        } else if (state is NavigateToUserProfilePageState) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => UserProfilePage(
                user: state.user,
              ),
            ),
          );
        } else if (state is NavigateToChangePasswordPageState) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AppUserVerifyPage(user: state.user),
            ),
          );
        } else if (state is LogoutUserAccountState) {
          logoutModal();
        }
      },
      builder: (context, state) {
        if (state is AccountLoadingState) {
          return const Center(child: XLoadingIndicator());
        } else if (state is AccountLoadedState) {
          final user = state.user;
          return Scaffold(
            appBar: AppBar(title: Text('Account'), centerTitle: false),
            body: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: AppConstant.GAP_SMALL,
                    ),
                    padding: const EdgeInsets.only(
                      right: AppConstant.GAP_SMALL
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppConstant.EDGE_GAP),
                      color: Theme.of(context).colorScheme.secondary,
                      boxShadow: AppConstant.appShadow,
                    ),
                    child: ListTile(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: AppConstant.GAP_SMALL,
                      ),
                      onTap: () {
                        context.read<UserAccountBloc>().add(
                          NavigateToUserProfileEvent(user: user),
                        );
                      },
                      iconColor: Theme.of(context).colorScheme.onPrimary,
                      leading: Container(
                        width: AppConstant.AVATAR_SIZE_SMALL,
                        height: AppConstant.AVATAR_SIZE_SMALL,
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
                      title: Text(
                        user.name ?? 'No name',
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        user.email,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          color: Theme.of(
                            context,
                          ).colorScheme.onPrimary.withOpacity(0.8),
                        ),
                      ),
                      trailing: XIcon(
                        icon: CupertinoIcons.chevron_right,
                        color: AppConstant.DISABLED_COLOR,
                        size: AppConstant.ICON_SIZE_SMALL,
                      ),
                    ),
                  ),
                  const XGap(gap: AppConstant.EDGE_GAP),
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
                        // APP PALETTE
                      XListTile(
                        label: 'Theme',
                        icon: LucideIcons.palette,
                        onTap: () {
                          context.read<UserAccountBloc>().add(
                            NavigateToThemeSettingEvent(),
                          );
                        },
                      ),
                        // CHANGE PASSWORD
                        XListTile(
                          label: 'Change Password',
                          icon: CupertinoIcons.lock,
                          onTap: () {
                            context.read<UserAccountBloc>().add(
                              NavigateToChangePasswordEvent(),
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
                        XListTile(
                          label: 'Log out',
                          icon: LucideIcons.logOut,
                          onTap: () {
                            context.read<UserAccountBloc>().add(
                              LogoutUserAccountEvent(),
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
        return const Center(child: XLoadingIndicator());
      },
    );
  }
}
