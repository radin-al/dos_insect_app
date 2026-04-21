
// import 'package:dos_insect_app/app/core/utils/user_role.dart';
// import 'package:dos_insect_app/app/features/admin/layout/admin_app_layout.dart';
// import 'package:dos_insect_app/app/features/auth/presentation/bloc/auth_bloc.dart';
// import 'package:dos_insect_app/app/features/auth/presentation/ui/login_page.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:dos_insect_app/app/features/user/layout/user_app_layout.dart';

// class AuthWrapper extends StatelessWidget {
//   const AuthWrapper({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return BlocListener<AuthBloc, AuthState>(
//       listener: (context, state) {
//         if (state is UnauthenticatedState) {
//           Navigator.of(context).pushAndRemoveUntil(
//             MaterialPageRoute(builder: (context) => const LoginPage()),
//             (route) => false,
//           );
//         }
//       },
//       child: BlocBuilder<AuthBloc, AuthState>(
//         builder: (context, state) {
//           if (state is AuthenticatedState) {
//             if (state.user.role == UserRole.admin) {
//               return const AdminAppLayout();
//             } else {
//               return const UserAppLayout();
//             }
//           } else {
//             return const LoginPage();
//           }
//         },
//       ),
//     );
//   }
// }
import 'package:dos_insect_app/app/core/utils/user_role.dart';
import 'package:dos_insect_app/app/features/admin/layout/admin_app_layout.dart';
import 'package:dos_insect_app/app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:dos_insect_app/app/features/auth/presentation/ui/login_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dos_insect_app/app/features/user/layout/user_app_layout.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is UnauthenticatedState) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const LoginPage()),
            (route) => false,
          );
        }

        // Show a message when the account was deleted by admin
        if (state is AuthErrorState &&
            state.message.contains('deleted by an administrator')) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                'Your account has been deleted by an administrator.',
              ),
              backgroundColor: Colors.red.shade700,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state is AuthLoadingState) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (state is AuthenticatedState) {
            if (state.user.role == UserRole.admin) {
              return const AdminAppLayout();
            } else {
              return const UserAppLayout();
            }
          }

          return const LoginPage();
        },
      ),
    );
  }
}
