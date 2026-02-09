
import 'package:ripeness_detection_app/app/components/loading/loading_indicator.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';
import 'package:ripeness_detection_app/app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:ripeness_detection_app/app/features/auth/presentation/ui/login_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LogoutAdminAccountPage extends StatefulWidget {
  const LogoutAdminAccountPage({super.key});

  @override
  State<LogoutAdminAccountPage> createState() => _LogoutAdminAccountPageState();
}

class _LogoutAdminAccountPageState extends State<LogoutAdminAccountPage> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    // Use ticker for duration (acts like a timer)
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: AppConstant.DURATION),
    );

    _controller.forward().whenComplete(() {
      if (mounted) {
        context.read<AuthBloc>().add(LogoutEvent());
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is UnauthenticatedState) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => const LoginPage()),
              (route) => false,
            );
          }
        },
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              XLoadingIndicator(),
              Text(
                'Logging out...',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
