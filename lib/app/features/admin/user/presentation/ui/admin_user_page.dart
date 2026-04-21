// ignore_for_file: deprecated_member_use, avoid_print, use_build_context_synchronously

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dos_insect_app/app/components/button/icon_button.dart';
import 'package:dos_insect_app/app/components/button/search_button_widget.dart';
import 'package:dos_insect_app/app/components/gap/custom_gap_widget.dart';
import 'package:dos_insect_app/app/components/loading/loading_indicator.dart';
import 'package:dos_insect_app/app/components/toast/toast_widget.dart';
import 'package:dos_insect_app/app/config/constant.dart';
import 'package:dos_insect_app/app/features/admin/user/presentation/bloc/admin_user_bloc.dart';
import 'package:dos_insect_app/app/features/admin/user/presentation/ui/partials/admin_view_user_profile_page.dart';
import 'package:dos_insect_app/app/features/admin/user/presentation/ui/partials/search_user_delegate.dart';
import 'package:dos_insect_app/app/features/auth/domain/entities/app_user.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:toastification/toastification.dart';

class AdminUserPage extends StatefulWidget {
  const AdminUserPage({super.key});

  @override
  State<AdminUserPage> createState() => _AdminUserPageState();
}

class _AdminUserPageState extends State<AdminUserPage> {
  final ScrollController _scrollController = ScrollController();
  final RefreshController _refreshController = RefreshController();
  String? _selectedYearLevelUid;

  @override
  void initState() {
    super.initState();
    context.read<AdminUserBloc>().add(AdminLoadUsers());
  }

  Future<void> _onRefresh() async {
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    init();
    _refreshController.refreshCompleted();
  }

  Future<void> init() async {
    context.read<AdminUserBloc>().add(AdminLoadUsers());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _refreshController.dispose();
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
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
          title: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstant.EDGE_GAP,
            ),
            child: Row(
              children: [
                Text('Users'),
                const XGap(gap: AppConstant.GAP_SMALL),
                Expanded(
                  child: XSearchButton(
                    label: 'Search',
                    icon: CupertinoIcons.search,
                    color: Theme.of(context).colorScheme.onPrimary,
                    onTap: () {
                      showSearch(
                        context: context,
                        delegate: AdminUserSearchDelegate(),
                      ).then((selectedUser) {
                        if (!mounted || selectedUser == null) return;
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AdminViewUserProfilePage(
                              user: selectedUser,
                            ),
                          ),
                        );
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        body: BlocConsumer<AdminUserBloc, AdminUserState>(
          listenWhen: (previous, current) => current is AdminUserActionState,
          buildWhen: (context, current) => current is! AdminUserActionState,
          listener: (context, state) {
            if (state is AdminUserAccountDeletedState) {
              if (!mounted) return;
              XToast.show(
                context: context,
                message: 'User deleted',
                toastType: ToastificationType.success,
                color: Theme.of(context).colorScheme.primary,
              );
            } else if (state is AdminUpdatedUserState) {
              if (!mounted) return;
              XToast.show(
                context: context,
                message: 'User updated',
                toastType: ToastificationType.success,
                color: Theme.of(context).colorScheme.primary,
              );
            } else if (state is NavigateToUserProfileState) {
              if (!mounted) return;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AdminViewUserProfilePage(
                    user: state.user,
                  ),
                ),
              );
            }
          },
          builder: (context, state) {
            if (state is AdminUserLoading) {
              return const Center(child: XLoadingIndicator());
            } else if (state is AdminUserLoaded) {
              return Column(
                children: [
                  // Filter button
                  Padding(
                    padding: const EdgeInsets.all(AppConstant.EDGE_GAP),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Showing all students (${state.users.length})',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        // XHugeIconButton(
                        //   onTap: () {
                        //     context.read<AdminUserBloc>().add(
                        //       LoadYearLevelsEvent(),
                        //     );
                        //   },
                        //   icon: HugeIcons.strokeRoundedFilterHorizontal,
                        //   color: Theme.of(context).colorScheme.onPrimary,
                        //   hasBackground: true,
                        // ),
                      ],
                    ),
                  ),
                  // User list
                  Expanded(
                    child: state.users.isEmpty
                        ? Center(
                            child: Text(
                              _selectedYearLevelUid == null
                                  ? 'No user yet.'
                                  : 'No students found for this year level.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          )
                        : SmartRefresher(
                            controller: _refreshController,
                            onRefresh: _onRefresh,
                            header: ClassicHeader(
                              textStyle: Theme.of(context).textTheme.bodySmall!,
                              refreshingIcon: CupertinoActivityIndicator(
                                color: Theme.of(context).colorScheme.onPrimary,
                              ),
                              refreshStyle: RefreshStyle.Follow,
                              refreshingText: '',
                              releaseText: '',
                              completeText: '',
                              failedText: '',
                              completeIcon: null,
                            ),
                            child: ListView.separated(
                              itemCount: state.users.length,
                              separatorBuilder: (context, index) =>
                                  const SizedBox.shrink(),
                              itemBuilder: (context, index) {
                                final user = state.users[index];
                                return Padding(
                                  padding: index == state.users.length - 1
                                      ? const EdgeInsets.only(
                                          bottom: AppConstant.EDGE_GAP * 6,
                                        )
                                      : EdgeInsets.zero,
                                  child: ListTile(
                                    onTap: () {
                                      context.read<AdminUserBloc>().add(
                                        NavigateToUserProfileEvent(user: user),
                                      );
                                    },
                                    leading: CircleAvatar(
                                      backgroundColor: AppConstant.DISABLED_COLOR,
                                      child: CachedNetworkImage(
                                        imageUrl: user.profilePhoto!,
                                        imageBuilder:
                                            (context, imageProvider) =>
                                                CircleAvatar(
                                                  backgroundImage:
                                                      imageProvider,
                                                ),
                                        placeholder: (context, url) =>
                                            XLoadingIndicator(),
                                        errorWidget: (context, url, error) =>
                                            Image.asset(
                                              'lib/app/core/assets/images/default_profile.png',
                                            ),
                                      ),
                                    ),
                                    title: Text(
                                      user.name!,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium!
                                          .copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                    subtitle: Text(
                                      user.email,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    ),
                                    trailing: XIconButton(
                                      onTap: () {
                                        deleteUserConfirmation(user);
                                      },
                                      icon: CupertinoIcons.trash,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onError,
                                      hasBackground: false,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                  ),
                ],
              );
            } else if (state is AdminUserError) {
              return Center(child: Text(state.message));
            }
            return Center(child: XLoadingIndicator());
          },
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
        padding: const WidgetStatePropertyAll(EdgeInsets.zero),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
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
