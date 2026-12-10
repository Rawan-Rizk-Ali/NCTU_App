import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:nctu_app/core/errors/app_exception.dart';
import '../../domain/entities/user_entity.dart';
import '../models/student_model.dart';
import '../models/teacher_model.dart';

class AuthRemoteDataSource {
  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  AuthRemoteDataSource({FirebaseAuth? auth, FirebaseFirestore? db})
      : _auth = auth ?? FirebaseAuth.instance,
        _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');

  // ───────────────────────── Sign up ─────────────────────────

  Future<StudentModel> signUpStudent({
    required String fullName,
    required String email,
    required String password,
    required String phone,
    required String universityId,
    required String code,
  }) {
    return _register<StudentModel>(
      email: email,
      password: password,
      build: (uid) => StudentModel(
        uid: uid,
        fullName: fullName.trim(),
        email: email.trim(),
        phone: phone.trim(),
        universityId: universityId.trim(),
        code: code.trim(),
      ),
      toMap: (m) => m.toMap(),
    );
  }

  Future<TeacherModel> signUpTeacher({
    required String fullName,
    required String email,
    required String password,
    required String phone,
    required String universityId,
    required String code,
    required String department,
    required String gender,
    required List<String> courses,
  }) {
    return _register<TeacherModel>(
      email: email,
      password: password,
      build: (uid) => TeacherModel(
        uid: uid,
        fullName: fullName.trim(),
        email: email.trim(),
        phone: phone.trim(),
        universityId: universityId.trim(),
        code: code.trim(),
        department: department.trim(),
        gender: gender,
        courses: courses,
      ),
      toMap: (m) => m.toMap(),
    );
  }
  Future<T> _register<T extends UserEntity>({
    required String email,
    required String password,
    required T Function(String uid) build,
    required Map<String, dynamic> Function(T model) toMap,
  }) async {
    UserCredential credential;
    try {
      credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _mapAuthError(e);
    }

    final uid = credential.user!.uid;
    final model = build(uid);

    try {
      await _users.doc(uid).set({
        ...toMap(model),
        'role': model.role,
      });
    } on FirebaseException catch (e) {
      try {
        await credential.user!.delete();
      } catch (_) {}
      throw _mapFirestoreError(e);
    }
    return model;
  }

  // ───────────────────────── Sign in ─────────────────────────

  Future<UserEntity> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return await _getUserData(credential.user!.uid);
    } on FirebaseAuthException catch (e) {
      throw _mapAuthError(e);
    } on FirebaseException catch (e) {
      throw _mapFirestoreError(e);
    }
  }

  Future<UserEntity?> getCurrentUser() async {
    final current = _auth.currentUser;
    if (current == null) return null;
    try {
      return await _getUserData(current.uid);
    } on FirebaseException catch (e) {
      throw _mapFirestoreError(e);
    }
  }

  Future<void> signOut() => _auth.signOut();

  Future<UserEntity> _getUserData(String uid) async {
    final doc = await _users.doc(uid).get();
    final data = doc.data();
    final role = data?['role'] as String?;

    if (!doc.exists || data == null || role == null) {
      throw const ServerException(
        message: 'User data not found.',
        code: 'user-data-not-found',
      );
    }

    return role == 'teacher'
        ? TeacherModel.fromMap(data)
        : StudentModel.fromMap(data);
  }


  AppException _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'network-request-failed':
        return NetworkException(code: e.code);
      case 'email-already-in-use':
        return ServerException(
            message: 'This email is already registered.', code: e.code);
      case 'invalid-email':
        return ServerException(
            message: 'Invalid email address.', code: e.code);
      case 'weak-password':
        return ServerException(
            message: 'Password is too weak (min 6 characters).',
            code: e.code);
      case 'invalid-credential':
      case 'user-not-found':
      case 'wrong-password':
        return ServerException(
            message: 'Incorrect email or password.', code: e.code);
      case 'too-many-requests':
        return ServerException(
            message: 'Too many attempts. Try again later.', code: e.code);
      default:
        return ServerException(
            message: e.message ?? 'Authentication failed.', code: e.code);
    }
  }

  AppException _mapFirestoreError(FirebaseException e) {
    switch (e.code) {
      case 'unavailable':
        return NetworkException(code: e.code);
      case 'permission-denied':
        return PermissionException(code: e.code);
      default:
        return ServerException(
            message: e.message ?? 'Server operation failed', code: e.code);
    }
  }
}