import 'package:flutter/foundation.dart';
import 'package:nctu_app/core/constant/app_strings.dart';

import '../../domain/entities/teacher_menu_item.dart';
import '../../domain/entities/teacher_profile.dart';
import '../../domain/use_cases/get_teacher_menu_items.dart';
import '../../domain/use_cases/get_teacher_profile.dart';
import '../../domain/use_cases/update_teacher_profile.dart';

class TeacherHomeProvider extends ChangeNotifier {
  final GetTeacherProfile _getProfile;
  final UpdateTeacherProfile _updateProfile;

  TeacherHomeProvider({
    required GetTeacherMenuItems getMenuItems,
    required GetTeacherProfile getProfile,
    required UpdateTeacherProfile updateProfile,
  })  : _getProfile = getProfile,
        _updateProfile = updateProfile {
    _items = getMenuItems();
    loadProfile();
  }

  late final List<TeacherMenuItem> _items;

  TeacherMenuId? _activeId;
  int _navIndex = 0;

  TeacherProfile? _profile;
  bool _isLoadingProfile = true;
  String? _error;

  bool _isUpdating = false;
  String? _updateError;

  bool _disposed = false;

  List<TeacherMenuItem> get items => _items;
  TeacherMenuId? get activeId => _activeId;
  int get navIndex => _navIndex;

  TeacherProfile? get profile => _profile;

  String get name => _profile?.name ?? '';
  String get gender => _profile?.gender ?? 'male';

  bool get isLoadingProfile => _isLoadingProfile;
  String? get error => _error;

  bool get isUpdating => _isUpdating;
  String? get updateError => _updateError;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> loadProfile() async {
    _isLoadingProfile = true;
    _error = null;
    _notify();

    try {
      _profile = await _getProfile();
    } catch (e) {
      _error = e.toString();
      debugPrint('TeacherProfile ERROR: $e');
    } finally {
      _isLoadingProfile = false;
      _notify();
    }
  }

  Future<bool> updateProfile({
    required String name,
    required String phone,
    required String department,
    required String gender,
    required List<String> courses,
  }) async {
    _isUpdating = true;
    _updateError = null;
    _notify();

    try {
      await _updateProfile(
        name: name,
        phone: phone,
        department: department,
        gender: gender,
        courses: courses,
      );

      final old = _profile;
      if (old != null) {
        // نحدّث البيانات محلياً عشان الهوم والبروفايل يتغيروا فوراً
        _profile = TeacherProfile(
          name: name.trim(),
          email: old.email,
          phone: phone.trim(),
          universityId: old.universityId,
          code: old.code,
          department: department.trim(),
          gender: gender,
          courses: courses,
        );
      }
      return true;
    } catch (e) {
      debugPrint('UpdateProfile ERROR: $e');
      _updateError = AppStrings.updateProfileFailed;
      return false;
    } finally {
      _isUpdating = false;
      _notify();
    }
  }

  void selectItem(TeacherMenuId id) {
    if (_activeId == id) return;
    _activeId = id;
    _notify();
  }

  void selectTab(int index) {
    if (_navIndex == index) return;
    _navIndex = index;
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}