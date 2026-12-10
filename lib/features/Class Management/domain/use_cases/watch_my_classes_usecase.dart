import '../entities/class_entity.dart';
import '../repositories/classes_repository.dart';

class WatchMyClassesUseCase {
  final ClassesRepository repository;
  const WatchMyClassesUseCase(this.repository);

  Stream<List<ClassEntity>> call() => repository.watchMyClasses();
}