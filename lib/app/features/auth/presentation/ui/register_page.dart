import 'package:dos_insect_app/app/components/app_icon_widget.dart';
import 'package:dos_insect_app/app/components/button/primary_button_widget.dart';
import 'package:dos_insect_app/app/components/gap/custom_gap_widget.dart';
import 'package:dos_insect_app/app/components/textfield/custom_textfield_widget.dart';
import 'package:dos_insect_app/app/components/toast/toast_widget.dart';
import 'package:dos_insect_app/app/config/constant.dart';
import 'package:dos_insect_app/app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:dos_insect_app/app/features/auth/presentation/ui/auth_wrapper.dart';
import 'package:dos_insect_app/app/features/auth/presentation/ui/login_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:toastification/toastification.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  void register() {
    final String username = nameController.text;
    final String email = emailController.text;
    final String pw = passwordController.text;

    if (email.isNotEmpty && pw.isNotEmpty) {
      context.read<AuthBloc>().add(
        RegisterEvent(name: username, email: email, password: pw),
      );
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
        if (state is AccountCreatedState) {
          XToast.show(
            context: context,
            message:
                'Your account has been successfully created. You can now log in.',
            toastType: ToastificationType.success,
            color: Theme.of(context).colorScheme.primary,
          );
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const LoginPage()),
            (route) => false,
          );
        } else if (state is AuthErrorState) {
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
        } else if (state is NavigateLoginPageClickedState) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const LoginPage()),
            (route) => false,
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          body: Center(
            child: SingleChildScrollView(
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(AppConstant.EDGE_GAP),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        XAppIcon(),
                        const XGap(gap: AppConstant.EDGE_GAP),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Create account',
                              style: Theme.of(context).textTheme.displayLarge
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                        const XGap(gap: AppConstant.GAP_LARGE),
                        XTextFormField(
                          controller: nameController,
                          hintText: 'Enter your name',
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your name';
                            }
                            return null;
                          },
                        ),
                        const XGap(gap: AppConstant.GAP_LARGE),
                        XTextFormField(
                          controller: emailController,
                          hintText: 'Enter your email',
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
                        const XGap(gap: AppConstant.GAP_LARGE),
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
                        const XGap(gap: AppConstant.GAP_LARGE),
                        XTextFormField(
                          controller: confirmPasswordController,
                          hintText: 'Re-enter your password',
                          isPassword: true,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please re-enter your password';
                            }
                            return null;
                          },
                        ),
                        const XGap(gap: AppConstant.GAP_LARGE),
                        XButton(
                          label: 'Register',
                          isLoading: state is AuthLoadingState,
                          onTap: state is AuthLoadingState
                              ? () {}
                              : () {
                                  if (_formKey.currentState!.validate()) {
                                    register();
                                  }
                                },
                        ),
                        const XGap(gap: AppConstant.GAP_LARGE),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Already have an account?',
                              style: Theme.of(context).textTheme.bodySmall!
                                  .copyWith(color: AppConstant.DISABLED_COLOR),
                            ),
                            const XGap(),
                            GestureDetector(
                              onTap: () {
                                context.read<AuthBloc>().add(
                                  NavigateLoginPageClickEvent(),
                                );
                              },
                              child: Text(
                                'Sign in',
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
