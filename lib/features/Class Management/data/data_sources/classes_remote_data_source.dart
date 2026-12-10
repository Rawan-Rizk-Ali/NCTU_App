import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:nctu_app/core/errors/app_exception.dart';
import '../models/class_model.dart';
import 'package:nctu_app/features/Authentication/data/models/student_model.dart';
class ClassesRemoteDataSource {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  ClassesRemoteDataSource({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  static const String _usersCollection = 'users';
  static const String _nameField = 'fullName';

  CollectionReference<Map<String, dynamic>> get _classes =>
      _firestore.collection('classes');


  Stream<List<ClassModel>> watchTeacherClasses() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(const <ClassModel>[]);

    return _classes.where('teacherId', isEqualTo: uid).snapshots().map((snap) {
      final list =
          snap.docs.map((d) => ClassModel.fromMap(d.id, d.data())).toList();
      list.sort((a, b) {
        final aT = a.createdAt;
        final bT = b.createdAt;
        if (aT == null && bT == null) return 0;
        if (aT == null) return -1; 
        if (bT == null) return 1;
        return bT.compareTo(aT);
      });
      return list;
    });
  }

  Stream<ClassModel?> watchClass(String id) {
    return _classes.doc(id).snapshots().map((doc) {
      final data = doc.data();
      if (!doc.exists || data == null) return null;
      return ClassModel.fromMap(doc.id, data);
    });
  }

  Future<ClassModel> createClass({
    required String name,
    required String level,
    required String description,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('No logged in user');

    final joinCode = await _generateUniqueJoinCode();
    final teacherName = await _resolveTeacherName(user);
    final doc = _classes.doc();

    final model = ClassModel(
      id: doc.id,
      name: name,
      level: level,
      description: description,
      joinCode: joinCode,
      teacherId: user.uid,
      teacherName: teacherName,
    );

    await doc.set(model.toMap());
    return model;
  }

  Future<String> _resolveTeacherName(User user) async {
    try {
      final doc =
          await _firestore.collection(_usersCollection).doc(user.uid).get();
      final name = (doc.data()?[_nameField] as String?)?.trim();
      if (name != null && name.isNotEmpty) return name;
    } catch (_) {}
    return user.displayName?.trim() ?? '';
  }

  Future<String> _generateUniqueJoinCode() async {
    final random = Random.secure();
    for (var i = 0; i < 5; i++) {
      final code = 'NCTU-${1000 + random.nextInt(9000)}';
      final snap =
          await _classes.where('joinCode', isEqualTo: code).limit(1).get();
      if (snap.docs.isEmpty) return code;
    }
    throw Exception('Could not generate a unique join code');
  }
  CollectionReference<Map<String, dynamic>> get _classesCol =>
    FirebaseFirestore.instance.collection('classes');

Future<void> updateClass({
  required String classId,
  required String name,
  required String level,
  required String description,
}) async {
  try {
    await _classesCol.doc(classId).update({
      'name': name.trim(),
      'level': level.trim(),
      'description': description.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  } on FirebaseException catch (e) {
    throw _mapError(e);
  }
}

Future<void> deleteClass(String classId) async {
  try {
    final classRef = _classesCol.doc(classId);
    final students = await classRef.collection('students').get();

    final batch = FirebaseFirestore.instance.batch();
    for (final d in students.docs) {
      batch.delete(d.reference);
    }
    batch.delete(classRef);
    await batch.commit();
  } on FirebaseException catch (e) {
    throw _mapError(e);
  }
}

Stream<List<StudentModel>> watchClassStudents(String classId) {
  return _classesCol
      .doc(classId)
      .collection('students')
      .orderBy('fullName')
      .snapshots()
      .map((snap) =>
          snap.docs.map((d) => StudentModel.fromMap(d.data())).toList());
}

Future<void> removeStudents({
  required String classId,
  required List<String> studentIds,
}) async {
  if (studentIds.isEmpty) return;
  try {
    final classRef = _classesCol.doc(classId);
    final batch = FirebaseFirestore.instance.batch();
    for (final uid in studentIds) {
      batch.delete(classRef.collection('students').doc(uid));
    }
    batch.update(classRef, {
      'studentsCount': FieldValue.increment(-studentIds.length),
    });
    await batch.commit();
  } on FirebaseException catch (e) {
    throw _mapError(e);
  }
}

AppException _mapError(FirebaseException e) {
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
Future<ClassModel> joinClassByCode(String joinCode) async {
  final user = _auth.currentUser;

  if (user == null) {
    throw const ServerException(
      message: 'Please login first.',
      code: 'unauthenticated',
    );
  }

  final normalizedCode = joinCode.trim().toUpperCase();

  if (normalizedCode.isEmpty) {
    throw const ServerException(
      message: 'Please enter the class code.',
      code: 'empty-code',
    );
  }

  try {
    final result = await _classes
        .where('joinCode', isEqualTo: normalizedCode)
        .limit(1)
        .get();

    if (result.docs.isEmpty) {
      throw const ServerException(
        message: 'Invalid class code. Please check and try again.',
        code: 'class-not-found',
      );
    }

    final classDocument = result.docs.first;
    final classReference = classDocument.reference;

    final userReference =
        _firestore.collection(_usersCollection).doc(user.uid);

    final studentReference =
        classReference.collection('students').doc(user.uid);

    await _firestore.runTransaction((transaction) async {
      final classSnapshot = await transaction.get(classReference);
      final userSnapshot = await transaction.get(userReference);
      final studentSnapshot = await transaction.get(studentReference);

      if (!classSnapshot.exists) {
        throw const ServerException(
          message: 'This class no longer exists.',
          code: 'class-not-found',
        );
      }

      if (!userSnapshot.exists || userSnapshot.data() == null) {
        throw const ServerException(
          message: 'Student account not found.',
          code: 'student-not-found',
        );
      }

      final studentData = userSnapshot.data()!;

      if (studentData['role'] != 'student') {
        throw const ServerException(
          message: 'Only student accounts can join classes.',
          code: 'invalid-role',
        );
      }

      if (!studentSnapshot.exists) {
        final student = StudentModel.fromMap({
          ...studentData,
          'uid': user.uid,
        });

        transaction.set(studentReference, {
          ...student.toMap(),
          'joinedAt': FieldValue.serverTimestamp(),
        });

        transaction.update(classReference, {
          'studentsCount': FieldValue.increment(1),
        });
      }
    });

    final updatedDocument = await classReference.get();
    final updatedData = updatedDocument.data();

    if (!updatedDocument.exists || updatedData == null) {
      throw const ServerException(
        message: 'Could not load class details.',
        code: 'class-not-found',
      );
    }

    return ClassModel.fromMap(
      updatedDocument.id,
      updatedData,
    );
  } on FirebaseException catch (e) {
    throw _mapError(e);
  }
}

Stream<List<ClassModel>> watchStudentClasses() {
  final uid = _auth.currentUser?.uid;

  if (uid == null) {
    return Stream.value(const <ClassModel>[]);
  }

  return _firestore
      .collectionGroup('students')
      .where('uid', isEqualTo: uid)
      .snapshots()
      .asyncMap((snapshot) async {
    final classReferences =
        <String, DocumentReference<Map<String, dynamic>>>{};

    for (final studentDoc in snapshot.docs) {
      final classReference = studentDoc.reference.parent.parent;

      if (classReference != null) {
        classReferences[classReference.id] = classReference;
      }
    }

    final classSnapshots = await Future.wait(
      classReferences.values.map((reference) => reference.get()),
    );

    final classes = classSnapshots
        .where((document) => document.exists && document.data() != null)
        .map(
          (document) => ClassModel.fromMap(
            document.id,
            document.data()!,
          ),
        )
        .toList();

    classes.sort((a, b) {
      if (a.createdAt == null) return 1;
      if (b.createdAt == null) return -1;
      return b.createdAt!.compareTo(a.createdAt!);
    });

    return classes;
  });
}
}