import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:nctu_app/features/Authentication/domain/use_cases/sign_up_student_usecase.dart';
import 'package:nctu_app/features/Authentication/domain/use_cases/sign_up_teacher_usecase.dart';
import 'package:provider/provider.dart';

import 'core/localization/app_localization.dart';
import 'core/localization/locale_provider.dart';
import 'core/routes/app_router.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';

// Authentication
import 'features/Authentication/data/data_sources/data_source.dart';
import 'features/Authentication/data/repositories_impl/auth_repository_impl.dart';
import 'features/Authentication/domain/use_cases/sign_in_usecase.dart';
import 'features/Authentication/domain/use_cases/sign_out_usecase.dart';
import 'features/Authentication/presentation/providers/auth_provider.dart';

// Teacher Home
import 'features/TeacherHome/data/data_sources/teacher_home_local_data_source.dart';
import 'features/TeacherHome/data/data_sources/teacher_profile_remote_data_source.dart';
import 'features/TeacherHome/data/repositories_impl/teacher_home_repository_impl.dart';

import 'features/TeacherHome/domain/use_cases/get_teacher_menu_items.dart';
import 'features/TeacherHome/domain/use_cases/get_teacher_profile.dart';
import 'features/TeacherHome/domain/use_cases/update_teacher_profile.dart';

import 'features/TeacherHome/presentation/provider/teacher_home_provider.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // الثيم واللغة المحفوظين بيتحمّلوا قبل أول شاشة
  final themeProvider = ThemeProvider();
  final localeProvider = LocaleProvider();
  await Future.wait([themeProvider.load(), localeProvider.load()]);

  runApp(
    ClassTrackApp(
      themeProvider: themeProvider,
      localeProvider: localeProvider,
    ),
  );
}

class ClassTrackApp extends StatelessWidget {
  final ThemeProvider themeProvider;
  final LocaleProvider localeProvider;

  const ClassTrackApp({
    super.key,
    required this.themeProvider,
    required this.localeProvider,
  });

  @override
  Widget build(BuildContext context) {
    // Authentication Dependencies
    final remote = AuthRemoteDataSource();
    final repository = AuthRepositoryImpl(remote);

    // Teacher Home Dependencies
    final teacherLocalDataSource = TeacherHomeLocalDataSource();

    final teacherRemoteDataSource = TeacherProfileRemoteDataSource();

    final teacherRepository = TeacherHomeRepositoryImpl(
      localDataSource: teacherLocalDataSource,
      remoteDataSource: teacherRemoteDataSource,
    );

    return MultiProvider(
      providers: [
        // Theme + Language
        ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
        ChangeNotifierProvider<LocaleProvider>.value(value: localeProvider),

        // Authentication Provider
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(
            signInUseCase: SignInUseCase(repository),
            signUpStudentUseCase: SignUpStudentUseCase(repository),
            signUpTeacherUseCase: SignUpTeacherUseCase(repository),
            signOutUseCase: SignOutUseCase(repository),
            repository: repository,
          ),
        ),

        // Teacher Home Provider
        ChangeNotifierProvider<TeacherHomeProvider>(
          create: (_) => TeacherHomeProvider(
            getMenuItems: GetTeacherMenuItems(teacherRepository),
            getProfile: GetTeacherProfile(teacherRepository),
            updateProfile: UpdateTeacherProfile(teacherRepository),
          ),
        ),
      ],
      child: Consumer2<ThemeProvider, LocaleProvider>(
        builder: (context, theme, language, _) => MaterialApp(
          debugShowCheckedModeBanner: false,

          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: theme.mode,

          locale: language.locale,
          localizationsDelegates: AppLocalization.delegates,
          supportedLocales: AppLocalization.supportedLocales,

          initialRoute: AppRoutes.SplashScreen,
          onGenerateRoute: AppRouter.onGenerateRoute,
        ),
      ),
    );
  }
}