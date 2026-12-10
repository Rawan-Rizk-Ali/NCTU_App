import '../entities/class_entity.dart';
import 'package:nctu_app/features/Authentication/domain/entities/student_entity.dart';
abstract class ClassesRepository {
  Future<ClassEntity> createClass({
    required String name,
    required String level,
    required String description,
  });

  Stream<List<ClassEntity>> watchMyClasses();

  Stream<ClassEntity?> watchClass(String id);
  Future<void> updateClass({
  required String classId,
  required String name,
  required String level,
  required String description,
});

Future<void> deleteClass(String classId);

Stream<List<StudentEntity>> watchClassStudents(String classId);
Future<void> removeStudents({
  required String classId,
  required List<String> studentIds,
});
Future<ClassEntity> joinClassByCode(String joinCode);
Stream<List<ClassEntity>> watchStudentClasses();
}