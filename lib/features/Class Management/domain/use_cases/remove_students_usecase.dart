import '../repositories/classes_repository.dart';

class RemoveStudentsUseCase {
  final ClassesRepository repository;
  const RemoveStudentsUseCase(this.repository);

  Future<void> call({
    required String classId,
    required List<String> studentIds,
  }) {
    return repository.removeStudents(
      classId: classId,
      studentIds: studentIds,
    );
  }
}