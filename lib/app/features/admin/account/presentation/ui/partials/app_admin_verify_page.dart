// ignore_for_file: deprecated_member_use
import 'package:ripeness_detection_app/app/components/button/back_button_widget.dart';
import 'package:ripeness_detection_app/app/components/button/primary_button_widget.dart';
import 'package:ripeness_detection_app/app/components/gap/custom_gap_widget.dart';
import 'package:ripeness_detection_app/app/components/textfield/custom_textfield_widget.dart';
import 'package:ripeness_detection_app/app/components/toast/toast_widget.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';
import 'package:ripeness_detection_app/app/features/admin/account/presentation/bloc/admin_account_bloc.dart';
import 'package:ripeness_detection_app/app/features/admin/account/presentation/ui/partials/app_admin_change_password_page.dart';
import 'package:ripeness_detection_app/app/features/auth/domain/entities/app_user.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:toastification/toastification.dart';

class AdminVerifyPasswordPage extends StatefulWidget {
  final AppUser user;
  const AdminVerifyPasswordPage({super.key, required this.user});

  @override
  State<AdminVerifyPasswordPage> createState() =>
      _AdminVerifyPasswordPageState();
}

class _AdminVerifyPasswordPageState extends State<AdminVerifyPasswordPage> {
  final TextEditingController passwordController = TextEditingController();

  @override
  void dispose() {
    super.dispose();
    passwordController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AdminAccountBloc, AdminAccountState>(
      listener: (context, state) {
        if (state is PasswordVerifiedState) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AppAdminChangePasswordPage(),
            ),
          );
        } else if (state is AdminAccountErrorActionState) {
          XToast.show(
            context: context,
            message: state.message,
            toastType: ToastificationType.error,
            color: Theme.of(context).colorScheme.onError,
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('Verify Password'),
          leading: Padding(
            padding: const EdgeInsets.only(left: AppConstant.GAP_SMALL),
            child: XBackButton(),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstant.GAP_SMALL,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text(
                'For your security, please enter your current password before creating a new one. This helps us confirm that it’s really you making the change.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const XGap(gap: AppConstant.EDGE_GAP),
              XTextFormField(
                controller: passwordController,
                hintText: 'Enter your password',
                isPassword: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your password';
                  }
                  return null;
                },
              ),
              const XGap(gap: AppConstant.EDGE_GAP * 2),
              BlocBuilder<AdminAccountBloc, AdminAccountState>(
                builder: (context, state) {
                  return XButton(
                    label: 'Continue',
                    isLoading: state is AdminVerifyingPasswordState,
                    onTap: state is AdminVerifyingPasswordState
                        ? () {}
                        : () {
                            context.read<AdminAccountBloc>().add(
                              VerifyAdminPasswordEvent(
                                user: widget.user,
                                password: passwordController.text,
                              ),
                            );
                          },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
