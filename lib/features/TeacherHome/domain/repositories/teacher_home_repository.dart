import '../entities/teacher_menu_item.dart';
import '../entities/teacher_profile.dart';

abstract class TeacherHomeRepository {
  List<TeacherMenuItem> getMenuItems();

  Future<TeacherProfile> getProfile();

  Future<void> updateProfile({
    required String name,
    required String phone,
    required String department,
    required String gender,
    required List<String> courses,
  });
}