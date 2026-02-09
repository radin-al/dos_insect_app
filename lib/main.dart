// ignore_for_file: depend_on_referenced_packages
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';
import 'package:ripeness_detection_app/app/core/themes/app_theme.dart';
import 'package:ripeness_detection_app/app/features/admin/account/presentation/bloc/admin_account_bloc.dart';
import 'package:ripeness_detection_app/app/features/admin/detectable/data/datasources/detectable_data_sources.dart';
import 'package:ripeness_detection_app/app/features/admin/detectable/data/repositories/detectable_repository_impl.dart';
import 'package:ripeness_detection_app/app/features/admin/detectable/presentation/bloc/detectable_bloc.dart';
import 'package:ripeness_detection_app/app/features/admin/user/data/datasource/user_remote_data_source.dart';
import 'package:ripeness_detection_app/app/features/admin/user/data/repositories/user_repository_impl.dart';
import 'package:ripeness_detection_app/app/features/admin/user/presentation/bloc/admin_user_bloc.dart';
import 'package:ripeness_detection_app/app/features/auth/data/firebase_auth_repo.dart';
import 'package:ripeness_detection_app/app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:ripeness_detection_app/app/features/auth/presentation/ui/auth_wrapper.dart';
import 'package:ripeness_detection_app/app/features/user/detectable/data/datasources/detectable_data_sources.dart';
import 'package:ripeness_detection_app/app/features/user/detectable/data/repositories/detectable_repository_impl.dart';
import 'package:ripeness_detection_app/app/features/user/detectable/presentation/bloc/detectable_bloc.dart';
import 'package:ripeness_detection_app/app/features/user/setting/presentation/bloc/user_account_bloc.dart';
import 'package:ripeness_detection_app/app/services/firebase/firebase.dart';
import 'package:ripeness_detection_app/app/services/supabase/supabase.dart';
import 'package:ripeness_detection_app/app/services/theme/theme_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // INITIALIZE FIREBASE AND SUPABASE
  await FirebaseService.init();
  await SupabaseService.init();

  final firestore = FirebaseFirestore.instance;

  final adminUserDataSource = UserRemoteDataSourceImpl(firestore);
  final adminUserRepository = UserRepositoryImpl(adminUserDataSource);

  final adminDetectableDataSource = AdminDetectableRemoteDataSourceImpl();
  final adminDetectableRepository = AdminDetectableRepositoryImpl(adminDetectableDataSource);

  final userDetectableDataSource = UserDetectableRemoteDataSourceImpl();
  final userDetectableRepository = UserDetectableRepositoryImpl(userDetectableDataSource);



  // ----- SERVICES ----- //
  final themeService = ThemeService();
  await themeService.init();

  runApp(
    MultiBlocProvider(
      providers: [
        // Auth
        BlocProvider<AuthBloc>(
          create: (context) =>
              AuthBloc(authRepo: FirebaseAuthRepo())
                ..add(AuthInitialEvent()),
        ),
        // Admin BloC
        BlocProvider<AdminAccountBloc>(
          create: (context) =>
              AdminAccountBloc(authRepo: FirebaseAuthRepo()),
        ),
        BlocProvider<AdminDetectableBloc>(
          create: (context) =>
              AdminDetectableBloc(adminDetectableRepository),
        ),
        BlocProvider<AdminUserBloc>(
          create: (context) => AdminUserBloc(adminUserRepository),
        ),
        // USER BloC
        BlocProvider<UserAccountBloc>(
          create: (context) =>
              UserAccountBloc(authRepo: FirebaseAuthRepo()),
        ),
        BlocProvider<UserDetectableBloc>(
          create: (context) =>
              UserDetectableBloc(userDetectableRepository),
        ),
      ],
      child: MultiProvider(
        providers: [ChangeNotifierProvider(create: (_) => themeService)],
        child: const App(),
      ),
    ),
  );
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (BuildContext context) => ThemeService()..init(),
      child: Consumer(
        builder: (context, ThemeService themeService, child) {
          return ToastificationWrapper(
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              title: AppConstant.APP_NAME,
              darkTheme: AppTheme.darkTheme,
              theme: themeService.isDark
                  ? AppTheme.darkTheme
                  : AppTheme.lightTheme,
              home: const AuthWrapper(),
            ),
          );
        },
      ),
    );
  }
}
