import '../entities/class_entity.dart';
import '../repositories/classes_repository.dart';

class WatchClassUseCase {
  final ClassesRepository repository;
  const WatchClassUseCase(this.repository);

  Stream<ClassEntity?> call(String id) => repository.watchClass(id);
}