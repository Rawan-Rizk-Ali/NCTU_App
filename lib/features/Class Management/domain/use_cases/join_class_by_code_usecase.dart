import '../entities/class_entity.dart';
import '../repositories/classes_repository.dart';

class JoinClassByCodeUseCase {
  final ClassesRepository repository;

  const JoinClassByCodeUseCase(this.repository);

  Future<ClassEntity> call(String joinCode) {
    return repository.joinClassByCode(joinCode);
  }
}