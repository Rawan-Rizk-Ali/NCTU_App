
import 'package:flutter/material.dart';

import 'package:nctu_app/features/Authentication/presentation/pages/login_screen.dart';
import 'package:nctu_app/features/Authentication/presentation/pages/role_selection_screen.dart';
import 'package:nctu_app/features/Authentication/presentation/pages/student_sign_up_screen.dart';
import 'package:nctu_app/features/Authentication/presentation/pages/teacher_sign_up_screen.dart';

import 'package:nctu_app/features/Class%20Management/domain/entities/class_entity.dart';
import 'package:nctu_app/features/Class%20Management/presentation/pages/class_details_page.dart';
import 'package:nctu_app/features/Class%20Management/presentation/pages/create_class_page.dart';
import 'package:nctu_app/features/Class%20Management/presentation/pages/my_classes_page.dart';

import 'package:nctu_app/features/QuiezMangament/presentation/pages/create_quiz_page.dart';

import 'package:nctu_app/features/Sessions/presentation/pages/select_class_page.dart';
import 'package:nctu_app/features/Sessions/presentation/pages/attendance_history_page.dart';

import 'package:nctu_app/features/SplashScreen/splash_screen.dart';

import 'package:nctu_app/features/StudentHome/presentation/pages/join_class_page.dart';
import 'package:nctu_app/features/StudentHome/presentation/pages/student_class_details_page.dart';
import 'package:nctu_app/features/StudentHome/presentation/pages/student_classes_page.dart';
import 'package:nctu_app/features/StudentHome/presentation/pages/student_home_page.dart';

import 'package:nctu_app/features/TeacherHome/presentation/pages/teacher_home_page.dart';
import 'package:nctu_app/features/TeacherHome/presentation/pages/teacher_profile_page.dart';

import 'app_routes.dart';

abstract final class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {

      // Authentication

      case AppRoutes.SplashScreen:
        return _page(const SplashScreen(), settings);

      case AppRoutes.LoginScreen:
        return _page(const LoginScreen(), settings);

      case AppRoutes.roleSelection:
        return _page(const RoleSelectionScreen(), settings);

      case AppRoutes.Sign_teacher:
        return _page(const TeacherSignUpScreen(), settings);

      case AppRoutes.Sign_student:
        return _page(const StudentSignUpScreen(), settings);

      // Teacher Home

      case AppRoutes.teacherHome:
        return _page(const TeacherHomePage(), settings);

      case AppRoutes.TeacherProfilePage:
        return _page(const TeacherProfilePage(), settings);

      // Student Home

      case AppRoutes.studentHome:
        return _page(const StudentHomePage(), settings);

      // Teacher Class Management

      case AppRoutes.myClasses:
        return _page(const MyClassesPage(), settings);

      case AppRoutes.createClass:
        return _page(const CreateClassPage(), settings);

      // Student Classes

      case AppRoutes.studentClasses:
        return _page(const StudentClassesPage(), settings);

      case AppRoutes.joinClass:
        return _page(const JoinClassPage(), settings);

      case AppRoutes.studentClassDetails:
        final args = settings.arguments;

        if (args is ClassEntity) {
          return _page(
            StudentClassDetailsPage(classEntity: args),
            settings,
          );
        }

        return _notFound(settings);

      // Teacher Class Details

      case AppRoutes.myClassesDetails:
        final args = settings.arguments;

        if (args is ClassEntity) {
          return _page(
            ClassDetailsPage(classEntity: args),
            settings,
          );
        }

        return _notFound(settings);

      // Sessions

      case AppRoutes.selectClass:
        return _page(const SelectClassPage(), settings);

      case AppRoutes.attendanceHistory:
        final args = settings.arguments;

        if (args is String) {
          return _page(
            AttendanceHistoryPage(teacherId: args),
            settings,
          );
        }

        return _notFound(settings);

      case AppRoutes.createQuiz:
        final args = settings.arguments;

        if (args is ClassEntity) {
          return _page(
            CreateQuizPage(
              classId: args.id,
              className: args.name,
            ),
            settings,
          );
        }

        return _notFound(settings);

      default:
        return _notFound(settings);
    }
  }

  static MaterialPageRoute<dynamic> _notFound(
    RouteSettings settings,
  ) {
    return _page(
      Scaffold(
        body: Center(
          child: Text(
            'No route defined for ${settings.name}',
          ),
        ),
      ),
      settings,
    );
  }

  static MaterialPageRoute<dynamic> _page(
    Widget page,
    RouteSettings settings,
  ) {
    return MaterialPageRoute(
      builder: (_) => page,
      settings: settings,
    );
  }
}
