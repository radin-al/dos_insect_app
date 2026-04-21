// ignore_for_file: deprecated_member_use
import 'package:dos_insect_app/app/components/app_icon_widget.dart';
import 'package:dos_insect_app/app/components/button/icon_label_button_widget.dart';
import 'package:dos_insect_app/app/components/button/primary_button_widget.dart';
import 'package:dos_insect_app/app/components/gap/custom_gap_widget.dart';
import 'package:dos_insect_app/app/components/textfield/custom_textfield_widget.dart';
import 'package:dos_insect_app/app/components/toast/toast_widget.dart';
import 'package:dos_insect_app/app/config/constant.dart';
import 'package:dos_insect_app/app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:dos_insect_app/app/features/auth/presentation/ui/auth_wrapper.dart';
import 'package:dos_insect_app/app/features/auth/presentation/ui/forgot_password_page.dart';
import 'package:dos_insect_app/app/features/auth/presentation/ui/register_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:toastification/toastification.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void login() {
    final String email = emailController.text;
    final String pw = passwordController.text;

    if (email.isNotEmpty && pw.isNotEmpty) {
      context.read<AuthBloc>().add(LoginEvent(email: email, password: pw));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter both email & password.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthErrorState) {
          XToast.show(
            context: context,
            message: state.message,
            toastType: ToastificationType.error,
            color: Theme.of(context).colorScheme.onError,
          );
        } else if (state is AuthenticatedState) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const AuthWrapper()),
            (route) => false,
          );
        } else if (state is NavigateRegisterPageClickedState) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const RegisterPage()),
            (route) => false,
          );
        } else if (state is NavigateToAccountRecoveryPageClickState) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ForgotAccountPage()),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          body: SingleChildScrollView(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppConstant.EDGE_GAP),
                child: Form(
                  key: _formKey,
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height,
                    width: double.infinity,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        XAppIcon(),
                        const XGap(gap: AppConstant.EDGE_GAP),
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: 'Welcome to ',
                                style: Theme.of(context).textTheme.displayLarge
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              TextSpan(
                                text: AppConstant.APP_NAME,
                                style: Theme.of(context).textTheme.displayLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppConstant.PRIMARY_COLOR,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        const XGap(gap: AppConstant.GAP_LARGE),
                        XTextFormField(
                          controller: emailController,
                          hintText: 'Email',
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your email';
                            }
                            if (!value.contains('@')) {
                              return 'Please enter a valid email';
                            }
                            return null;
                          },
                        ),
                        const XGap(gap: AppConstant.EDGE_GAP),
                        XTextFormField(
                          controller: passwordController,
                          hintText: 'Password',
                          isPassword: true,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your password';
                            }
                            return null;
                          },
                        ),
                        const XGap(gap: AppConstant.EDGE_GAP),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            InkWell(
                              onTap: () {
                                context.read<AuthBloc>().add(
                                  NavigateToAccountRecoveryPageClickEvent(),
                                );
                              },
                              child: Text(
                                'Forgot Password?',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                        const XGap(gap: AppConstant.GAP_LARGE),
                        XButton(
                          label: 'Sign in',
                          isLoading: state is AuthLoadingState,
                          onTap: state is AuthLoadingState
                              ? () {}
                              : () {
                                  if (_formKey.currentState!.validate()) {
                                    context.read<AuthBloc>().add(
                                      LoginEvent(
                                        email: emailController.text.trim(),
                                        password: passwordController.text
                                            .trim(),
                                      ),
                                    );
                                  }
                                },
                        ),
                        const XGap(gap: AppConstant.EDGE_GAP),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Divider(
                                color: AppConstant.DISABLED_COLOR.withOpacity(
                                  0.8,
                                ),
                                thickness: 0,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppConstant.EDGE_GAP,
                              ),
                              child: Text(
                                'Or',
                                style: Theme.of(context).textTheme.bodySmall!
                                    .copyWith(
                                      color: AppConstant.DISABLED_COLOR,
                                    ),
                              ),
                            ),
                            Expanded(
                              child: Divider(
                                color: AppConstant.DISABLED_COLOR.withOpacity(
                                  0.8,
                                ),
                                thickness: 0,
                              ),
                            ),
                          ],
                        ),
                        const XGap(gap: AppConstant.EDGE_GAP),
                        XIconWithLabelButton(
                          imagePath: 'lib/app/core/assets/socials/google.png',
                          label: 'Continue with Google',
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.onPrimary.withOpacity(0.05),
                          foregroundColor: Theme.of(
                            context,
                          ).colorScheme.onPrimary,
                          isLoading: state is AuthSignInWithGoogleLoadingState,
                          onTap: state is AuthSignInWithGoogleLoadingState
                              ? () {}
                              : () {
                                  context.read<AuthBloc>().add(
                                    SignInWithGoogleEvent(),
                                  );
                                },
                        ),
                        const XGap(gap: AppConstant.GAP_LARGE),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Don\'t have an account?',
                              style: Theme.of(context).textTheme.bodySmall!
                                  .copyWith(color: AppConstant.DISABLED_COLOR),
                            ),
                            const XGap(),
                            GestureDetector(
                              onTap: () {
                                context.read<AuthBloc>().add(
                                  NavigateRegisterPageClickEvent(),
                                );
                              },
                              child: Text(
                                'Register',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                      fontWeight: FontWeight.w500,
                                    ),
                              ),
                            ),
                          ],
                        ),
                        const XGap(gap: AppConstant.GAP_LARGE),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
