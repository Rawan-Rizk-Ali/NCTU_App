
import '../../domain/entities/teacher_menu_item.dart';
import '../../domain/entities/teacher_profile.dart';
import '../../domain/repositories/teacher_home_repository.dart';

import '../data_sources/teacher_home_local_data_source.dart';
import '../data_sources/teacher_profile_remote_data_source.dart';

class TeacherHomeRepositoryImpl implements TeacherHomeRepository {
  final TeacherHomeLocalDataSource localDataSource;
  final TeacherProfileRemoteDataSource remoteDataSource;

  const TeacherHomeRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });

  @override
  List<TeacherMenuItem> getMenuItems() {
    return localDataSource.getMenuItems();
  }

  @override
  Future<TeacherProfile> getProfile() {
    return remoteDataSource.getProfile();
  }
    @override
  Future<void> updateProfile({
    required String name,
    required String phone,
    required String department,
    required String gender,
    required List<String> courses,
  }) {
    return remoteDataSource.updateProfile(
      name: name,
      phone: phone,
      department: department,
      gender: gender,
      courses: courses,
    );
  }
}
