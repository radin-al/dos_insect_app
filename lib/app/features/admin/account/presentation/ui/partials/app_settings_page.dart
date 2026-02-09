// ignore_for_file: deprecated_member_use
import 'package:ripeness_detection_app/app/components/button/back_button_widget.dart';
import 'package:ripeness_detection_app/app/components/gap/custom_gap_widget.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';
import 'package:ripeness_detection_app/app/features/admin/account/presentation/bloc/admin_account_bloc.dart';
import 'package:ripeness_detection_app/app/features/admin/account/presentation/widgets/custom_list_tile_widget.dart';
import 'package:ripeness_detection_app/app/components/modal_button_widget.dart';
import 'package:ripeness_detection_app/app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons/lucide_icons.dart';

class AdminSettingsPage extends StatefulWidget {
  const AdminSettingsPage({super.key});

  @override
  State<AdminSettingsPage> createState() => _AdminSettingsPageState();
}

class _AdminSettingsPageState extends State<AdminSettingsPage> {
  Future<dynamic> deleteAccountModal() {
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
                    'Are you sure you want to delete your account? This action cannot be undone.',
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
                        label: 'Yes, delete',
                        onTap: () {
                          context.read<AuthBloc>().add(DeleteAccountEvent());
                          Navigator.pop(context);
                        },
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
    return BlocListener<AdminAccountBloc, AdminAccountState>(
      listener: (context, state) {},
      child: Scaffold(
        appBar: AppBar(
          title: Text('Settings'),
          leading: Padding(
            padding: const EdgeInsets.only(left: AppConstant.GAP_SMALL),
            child: XBackButton(),
          ),
        ),
        body: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                children: [
                  // APP PALETTE
                  XListTile(
                    label: 'Theme',
                    icon: LucideIcons.palette,
                    onTap: () {
                      context.read<AdminAccountBloc>().add(
                        NavigateToThemeSettingEvent(),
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
                  // CHANGE PASSWORD
                  XListTile(
                    label: 'Change Password',
                    icon: CupertinoIcons.lock,
                    onTap: () {
                      context.read<AdminAccountBloc>().add(
                        NavigateToChangePasswordEvent(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
