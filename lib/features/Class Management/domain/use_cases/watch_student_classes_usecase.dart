import '../entities/class_entity.dart';
import '../repositories/classes_repository.dart';

class WatchStudentClassesUseCase {
  final ClassesRepository repository;

  const WatchStudentClassesUseCase(this.repository);

  Stream<List<ClassEntity>> call() {
    return repository.watchStudentClasses();
  }
}