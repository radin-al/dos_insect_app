// ignore_for_file: deprecated_member_use
import 'package:ripeness_detection_app/app/components/button/back_button_widget.dart';
import 'package:ripeness_detection_app/app/components/button/primary_button_widget.dart';
import 'package:ripeness_detection_app/app/components/gap/custom_gap_widget.dart';
import 'package:ripeness_detection_app/app/components/textfield/custom_textfield_widget.dart';
import 'package:ripeness_detection_app/app/components/toast/toast_widget.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';
import 'package:ripeness_detection_app/app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:ripeness_detection_app/app/features/auth/presentation/ui/password_reset_link_sent_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:toastification/toastification.dart';

class ForgotAccountPage extends StatefulWidget {
  const ForgotAccountPage({super.key});

  @override
  State<ForgotAccountPage> createState() => _ForgotAccountPageState();
}

class _ForgotAccountPageState extends State<ForgotAccountPage> {
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  @override
  void dispose() {
    super.dispose();
    emailController.dispose();
    passwordController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is PasswordResetLinkSentState) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (_) => const PasswordResetLinkSentPage(),
            ),
            (route) => false,
          );
        } else if (state is AuthErrorState) {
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
          title: Text('Account Recovery'),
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
                controller: emailController,
                hintText: 'Enter your email',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your password';
                  }
                  return null;
                },
              ),
              const XGap(gap: AppConstant.GAP_LARGE),
              BlocBuilder<AuthBloc, AuthState>(
                builder: (context, state) {
                  return XButton(
                    label: 'Continue',
                    isLoading: state is VerifyingEmailActionState,
                    onTap: state is VerifyingEmailActionState
                        ? () {}
                        : () {
                            context.read<AuthBloc>().add(
                              ForgotPasswordClickEvent(
                                email: emailController.text.trim(),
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
