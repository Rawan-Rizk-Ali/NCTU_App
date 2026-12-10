
import '../entities/teacher_profile.dart';
import '../repositories/teacher_home_repository.dart';

class GetTeacherProfile {
  final TeacherHomeRepository repository;

  const GetTeacherProfile(this.repository);

  Future<TeacherProfile> call() {
    return repository.getProfile();
  }
}
