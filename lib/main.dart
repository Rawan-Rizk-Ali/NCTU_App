import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:nctu_app/core/constant/app_color.dart';
import 'package:nctu_app/features/Authentication/domain/use_cases/sign_up_student_usecase.dart';
import 'package:nctu_app/features/Authentication/domain/use_cases/sign_up_teacher_usecase.dart';
import 'package:provider/provider.dart';

import 'core/localization/app_localization.dart';
import 'core/routes/app_router.dart';
import 'core/routes/app_routes.dart';
import 'features/Authentication/data/data_sources/data_source.dart';
import 'features/Authentication/data/repositories_impl/auth_repository_impl.dart';
import 'features/Authentication/domain/use_cases/sign_in_usecase.dart';
import 'features/Authentication/domain/use_cases/sign_out_usecase.dart';
import 'features/Authentication/presentation/providers/auth_provider.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const ClassTrackApp());
}

class ClassTrackApp extends StatelessWidget {
  const ClassTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    final remote = AuthRemoteDataSource();
    final repository = AuthRepositoryImpl(remote);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(
            signInUseCase: SignInUseCase(repository),
            signUpStudentUseCase: SignUpStudentUseCase(repository),
            signUpTeacherUseCase: SignUpTeacherUseCase(repository),
            signOutUseCase: SignOutUseCase(repository),
            repository: repository,
          ),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          fontFamily: 'Poppins',
          fontFamilyFallback: const ['Cairo'],
          scaffoldBackgroundColor: AppColors.screenBackground,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primaryGreen,
          ),
        ),
        localizationsDelegates: AppLocalization.delegates,
        supportedLocales: AppLocalization.supportedLocales,
        initialRoute: AppRoutes.SplashScreen,
        onGenerateRoute: AppRouter.onGenerateRoute,
      ),
    );
  }
}