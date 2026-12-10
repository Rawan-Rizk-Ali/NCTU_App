import '../repositories/classes_repository.dart';

class UpdateClassUseCase {
  final ClassesRepository repository;
  const UpdateClassUseCase(this.repository);

  Future<void> call({
    required String classId,
    required String name,
    required String level,
    required String description,
  }) {
    return repository.updateClass(
      classId: classId,
      name: name,
      level: level,
      description: description,
    );
  }
}