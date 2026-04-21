
import 'package:fluentui_icons/fluentui_icons.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dos_insect_app/app/components/loading/loading_indicator.dart';
import 'package:dos_insect_app/app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:dos_insect_app/app/features/auth/presentation/ui/login_page.dart';
import 'package:dos_insect_app/app/features/user/camera/presentation/ui/presentation/ui/single_image_screen.dart';
import 'package:dos_insect_app/app/features/user/dashboard/presentation/ui/user_dashboard_page.dart';
import 'package:dos_insect_app/app/features/user/detectable/presentation/ui/detectable_page.dart';
import 'package:dos_insect_app/app/features/user/setting/presentation/ui/user_account_page.dart';

class UserAppLayout extends StatefulWidget {
  const UserAppLayout({super.key});

  @override
  State<UserAppLayout> createState() => _UserAppLayoutState();
}

class _UserAppLayoutState extends State<UserAppLayout> {
  final List<Widget> pages = [
    const UserDashboardPage(),
    const SingleImageScreen(),
    const UserDetectablePage(),
    const UserAccountPage(),
  ];

  int currentPageIndex = 0;

  @override
  void initState() {
    super.initState();
  }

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
          icon: Icon(FluentSystemIcons.ic_fluent_home_regular),
          activeIcon: Icon(FluentSystemIcons.ic_fluent_home_filled),
          label: 'Dashboard',
        ),
        BottomNavigationBarItem(
          icon: Icon(CupertinoIcons.camera),
          activeIcon: Icon(CupertinoIcons.camera_fill),
          label: 'Classify',
        ),
        BottomNavigationBarItem(
          icon: Icon(FluentSystemIcons.ic_fluent_leaf_two_regular),
          activeIcon: Icon(FluentSystemIcons.ic_fluent_leaf_two_filled),
          label: 'Detectable',
        ),
        BottomNavigationBarItem(
          icon: Icon(FluentSystemIcons.ic_fluent_person_regular),
          activeIcon: Icon(FluentSystemIcons.ic_fluent_person_filled),
          label: 'Profile',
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
