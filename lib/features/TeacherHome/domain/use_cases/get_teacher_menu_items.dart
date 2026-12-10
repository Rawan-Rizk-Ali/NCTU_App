import '../entities/teacher_menu_item.dart';
import '../repositories/teacher_home_repository.dart';

class GetTeacherMenuItems {
  final TeacherHomeRepository repository;
  const GetTeacherMenuItems(this.repository);

  List<TeacherMenuItem> call() => repository.getMenuItems();
}