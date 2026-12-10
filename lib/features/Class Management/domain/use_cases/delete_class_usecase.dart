import '../repositories/classes_repository.dart';

class DeleteClassUseCase {
  final ClassesRepository repository;
  const DeleteClassUseCase(this.repository);

  Future<void> call(String classId) => repository.deleteClass(classId);
}