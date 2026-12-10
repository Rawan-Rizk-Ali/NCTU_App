import '../entities/class_entity.dart';
import '../repositories/classes_repository.dart';

class CreateClassUseCase {
  final ClassesRepository repository;
  const CreateClassUseCase(this.repository);

  Future<ClassEntity> call({
    required String name,
    required String level,
    required String description,
  }) =>
      repository.createClass(
        name: name,
        level: level,
        description: description,
      );
}