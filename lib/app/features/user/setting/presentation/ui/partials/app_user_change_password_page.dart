// ignore_for_file: deprecated_member_use
import 'package:ripeness_detection_app/app/components/button/primary_button_widget.dart';
import 'package:ripeness_detection_app/app/components/gap/custom_gap_widget.dart';
import 'package:ripeness_detection_app/app/components/loading/loading_indicator.dart';
import 'package:ripeness_detection_app/app/components/textfield/custom_textfield_with_label_widget.dart';
import 'package:ripeness_detection_app/app/components/toast/toast_widget.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';
import 'package:ripeness_detection_app/app/features/user/setting/presentation/bloc/user_account_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:toastification/toastification.dart';

class AppUserChangePasswordPage extends StatefulWidget {
  const AppUserChangePasswordPage({super.key});

  @override
  State<AppUserChangePasswordPage> createState() =>
      _AppUserChangePasswordPageState();
}

class _AppUserChangePasswordPageState extends State<AppUserChangePasswordPage> {
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController passwordConfirmationController =
      TextEditingController();

  final formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    super.dispose();
    newPasswordController.dispose();
    passwordConfirmationController.dispose();
  }

  void changePassword() {
    if (formKey.currentState!.validate()) {
      context.read<UserAccountBloc>().add(
        ChangeUserPasswordEvent(newPassword: newPasswordController.text),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<UserAccountBloc, UserAccountState>(
      listenWhen: (previous, current) => current is AccountActionState,
      buildWhen: (context, current) => current is! AccountActionState,
      listener: (context, state) {
        if (state is UserUpdatedState) {
          XToast.show(
            context: context,
            message: 'Password changed successfully',
            toastType: ToastificationType.success,
            color: Theme.of(context).colorScheme.primary,
          );
          Navigator.of(context).popUntil((route) => route.isFirst);
        } else if (state is AccountErrorActionState) {
          XToast.show(
            context: context,
            message: state.message,
            toastType: ToastificationType.success,
            color: Theme.of(context).colorScheme.primary,
          );
        }
      },
      builder: (context, state) {
        if (state is AccountLoadingState) {
          return const Scaffold(body: Center(child: XLoadingIndicator()));
        }
        if (state is AccountLoadedState) {
          // final user = state.user;
          return Scaffold(
            appBar: AppBar(title: Text('Change Password'), centerTitle: false),
            body: Form(
              key: formKey,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstant.GAP_SMALL,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    XTextFormFieldWithLabel(
                      controller: newPasswordController,
                      label: 'New Password',
                      hintText: 'Enter your new password',
                      isPassword: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your new password';
                        } else if (value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),
                    const XGap(gap: AppConstant.EDGE_GAP),
                    XTextFormFieldWithLabel(
                      controller: passwordConfirmationController,
                      label: 'Password Confirmation',
                      hintText: 'Re-enter your password',
                      isPassword: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please re-enter your password';
                        } else if (value != newPasswordController.text) {
                          return 'Passwords do not match';
                        } else if (value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),
                    const XGap(gap: AppConstant.GAP_LARGE),
                    BlocBuilder<UserAccountBloc, UserAccountState>(
                      builder: (context, state) {
                        return XButton(
                          label: 'Change Password',
                          isLoading: state is UserUpdatingState,
                          onTap: state is UserUpdatingState
                              ? () {}
                              : () {
                                  changePassword();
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
        return const Scaffold(body: Center(child: XLoadingIndicator()));
      },
    );
  }
}
