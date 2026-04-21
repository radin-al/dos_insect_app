import 'package:dos_insect_app/app/components/loading/loading_indicator.dart';
import 'package:dos_insect_app/app/features/admin/account/presentation/ui/admin_account_page.dart';
import 'package:dos_insect_app/app/features/admin/admin_dashboard/admin_dashboard_page.dart';
import 'package:dos_insect_app/app/features/admin/detectable/presentation/ui/detectable_page.dart';
import 'package:dos_insect_app/app/features/admin/user/presentation/ui/admin_user_page.dart';
import 'package:dos_insect_app/app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:fluentui_icons/fluentui_icons.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:amicons/amicons.dart';
import 'package:dos_insect_app/app/features/auth/presentation/ui/login_page.dart';

class AdminAppLayout extends StatefulWidget {
  const AdminAppLayout({super.key});

  @override
  State<AdminAppLayout> createState() => _AdminAppLayoutState();
}

class _AdminAppLayoutState extends State<AdminAppLayout> {
  final List<Widget> pages = [
    const AdminDashboardPage(),
    const AdminDetectablePage(),
    const AdminUserPage(),
    const AdminAccountPage(),
  ];

  int currentPageIndex = 0;

  void onScreenChange(int index) {
    setState(() {
      currentPageIndex = index;
    });
  }

  BottomNavigationBar _userBottomNavigationBar() {
    return BottomNavigationBar(
      currentIndex: currentPageIndex,
      onTap: onScreenChange,
      unselectedFontSize: 12,
      selectedLabelStyle: GoogleFonts.quicksand(fontSize: 12),
      unselectedLabelStyle: GoogleFonts.quicksand(fontSize: 12),
      items: [
        BottomNavigationBarItem(
          icon: Icon(Amicons.iconly_graph_curved),
          activeIcon: Icon(Amicons.iconly_graph_fill),
          label: 'Analytics',
        ),
        BottomNavigationBarItem(
          icon: Icon(FluentSystemIcons.ic_fluent_leaf_two_regular),
          activeIcon: Icon(FluentSystemIcons.ic_fluent_leaf_two_filled),
          label: 'Detectables',
        ),
        BottomNavigationBarItem(
          icon: Icon(CupertinoIcons.person_2),
          activeIcon: Icon(CupertinoIcons.person_2_fill),
          label: 'Users',
        ),
        BottomNavigationBarItem(
          icon: Icon(FluentSystemIcons.ic_fluent_person_regular),
          activeIcon: Icon(FluentSystemIcons.ic_fluent_person_filled),
          label: 'Account',
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (previous, current) {
        return current is UnauthenticatedState;
      },
      listener: (context, state) {
        if (state is UnauthenticatedState) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const LoginPage()),
            (route) => false,
          );
        }
      },
      builder: (context, state) {
        if (state is AuthenticatedState) {
          final screens = pages;

          // Ensure currentPageIndex is within bounds
          if (currentPageIndex >= screens.length) {
            currentPageIndex = screens.length - 1;
          }

          return Scaffold(
              body: screens[currentPageIndex],
              bottomNavigationBar: _userBottomNavigationBar(),
          );
        }
        return const Scaffold(body: Center(child: XLoadingIndicator()));
      },
    );
  }
}
