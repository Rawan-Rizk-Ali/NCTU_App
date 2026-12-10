import 'package:nctu_app/core/constant/app_strings.dart';
import '../../domain/entities/teacher_menu_item.dart';
import '../models/teacher_menu_item_model.dart';

class TeacherHomeLocalDataSource {
  const TeacherHomeLocalDataSource();

  List<TeacherMenuItemModel> getMenuItems() => const [
        TeacherMenuItemModel(
          id: TeacherMenuId.startAttendance,
          title: AppStrings.startNewAttendance,
          subtitle: AppStrings.chooseModeAndConfigureSession,
        ),
        TeacherMenuItemModel(
          id: TeacherMenuId.myClasses,
          title: AppStrings.myClasses,
          subtitle: AppStrings.manageYourClasses,
        ),
        TeacherMenuItemModel(
          id: TeacherMenuId.attendanceHistory,
          title: AppStrings.attendanceHistory,
          subtitle: AppStrings.viewPastSessions,
        ),
        TeacherMenuItemModel(
          id: TeacherMenuId.quizResults,
          title: AppStrings.quizResults,
          subtitle: AppStrings.checkStudentsPerformance,
        ),
      ];
}