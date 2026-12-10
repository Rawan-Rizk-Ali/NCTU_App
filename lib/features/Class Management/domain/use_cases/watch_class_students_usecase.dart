import 'package:nctu_app/features/Authentication/domain/entities/student_entity.dart';
import '../repositories/classes_repository.dart';

class WatchClassStudentsUseCase {
  final ClassesRepository repository;
  const WatchClassStudentsUseCase(this.repository);

  Stream<List<StudentEntity>> call(String classId) =>
      repository.watchClassStudents(classId);
}