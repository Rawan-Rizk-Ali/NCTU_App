import '../../domain/entities/class_entity.dart';
import '../../domain/repositories/classes_repository.dart';
import '../data_sources/classes_remote_data_source.dart';
import 'package:nctu_app/features/Authentication/domain/entities/student_entity.dart';


class ClassesRepositoryImpl implements ClassesRepository {
  final ClassesRemoteDataSource dataSource;
  const ClassesRepositoryImpl(this.dataSource);

  @override
  Future<ClassEntity> createClass({
    required String name,
    required String level,
    required String description,
  }) =>
      dataSource.createClass(
        name: name,
        level: level,
        description: description,
      );

  @override
  Stream<List<ClassEntity>> watchMyClasses() =>
      dataSource.watchTeacherClasses();

  @override
  Stream<ClassEntity?> watchClass(String id) => dataSource.watchClass(id);
  @override
@override
@override
Future<void> updateClass({
  required String classId,
  required String name,
  required String level,
  required String description,
}) {
  return dataSource.updateClass(
    classId: classId,
    name: name,
    level: level,
    description: description,
  );
}

@override
Future<void> deleteClass(String classId) => dataSource.deleteClass(classId);

@override
Stream<List<StudentEntity>> watchClassStudents(String classId) =>
    dataSource.watchClassStudents(classId);

@override
Future<void> removeStudents({
  required String classId,
  required List<String> studentIds,
}) {
  return dataSource.removeStudents(classId: classId, studentIds: studentIds);
}
@override
Future<ClassEntity> joinClassByCode(String joinCode) {
  return dataSource.joinClassByCode(joinCode);
}
@override
Stream<List<ClassEntity>> watchStudentClasses() {
  return dataSource.watchStudentClasses();
}
}