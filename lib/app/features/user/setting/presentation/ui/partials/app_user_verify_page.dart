// ignore_for_file: deprecated_member_use
import 'package:ripeness_detection_app/app/components/button/primary_button_widget.dart';
import 'package:ripeness_detection_app/app/components/gap/custom_gap_widget.dart';
import 'package:ripeness_detection_app/app/components/textfield/custom_textfield_widget.dart';
import 'package:ripeness_detection_app/app/components/toast/toast_widget.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';
import 'package:ripeness_detection_app/app/features/auth/domain/entities/app_user.dart';
import 'package:ripeness_detection_app/app/features/user/setting/presentation/bloc/user_account_bloc.dart';
import 'package:ripeness_detection_app/app/features/user/setting/presentation/ui/partials/app_user_change_password_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:toastification/toastification.dart';

class AppUserVerifyPage extends StatefulWidget {
  final AppUser user;
  const AppUserVerifyPage({super.key, required this.user});

  @override
  State<AppUserVerifyPage> createState() => _AppUserVerifyPageState();
}

class _AppUserVerifyPageState extends State<AppUserVerifyPage> {
  final TextEditingController passwordController = TextEditingController();

  @override
  void dispose() {
    super.dispose();
    passwordController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<UserAccountBloc, UserAccountState>(
      listener: (context, state) {
        if (state is PasswordVerifiedState) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AppUserChangePasswordPage(),
            ),
          );
        } else if (state is AccountErrorActionState) {
          XToast.show(
            context: context,
            message: state.message,
            toastType: ToastificationType.error,
            color: Theme.of(context).colorScheme.onError,
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text('Verify Password'), centerTitle: false),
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
              BlocBuilder<UserAccountBloc, UserAccountState>(
                builder: (context, state) {
                  return XButton(
                    label: 'Continue',
                    isLoading: state is UserVerifyingPasswordState,
                    onTap: state is UserVerifyingPasswordState
                        ? () {}
                        : () {
                            context.read<UserAccountBloc>().add(
                              VerifyUserPasswordEvent(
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
