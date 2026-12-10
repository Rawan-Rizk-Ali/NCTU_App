
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:nctu_app/features/Class%20Management/data/models/class_model.dart';

class StudentClassesProvider extends ChangeNotifier {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  StudentClassesProvider({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance {
    _listenToStudentClasses();
  }

  StreamSubscription<List<ClassModel>>? _subscription;

  List<ClassModel> _classes = [];

  bool _isLoading = true;
  String? _errorMessage;

  List<ClassModel> get classes => _classes;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void _listenToStudentClasses() {
    final uid = _auth.currentUser?.uid;

    if (uid == null) {
      _isLoading = false;
      _errorMessage = 'Please login first.';
      notifyListeners();
      return;
    }

    final stream = _firestore
        .collectionGroup('students')
        .where('uid', isEqualTo: uid)
        .snapshots()
        .asyncMap((snapshot) async {
      // Get unique class references
      final classReferences =
          <String, DocumentReference<Map<String, dynamic>>>{};

      for (final studentDoc in snapshot.docs) {
        final classReference = studentDoc.reference.parent.parent;

        if (classReference != null &&
            classReference.parent.id == 'classes') {
          classReferences[classReference.id] = classReference;
        }
      }

      // Fetch class documents
      final classSnapshots = await Future.wait(
        classReferences.values.map((reference) => reference.get()),
      );

      final classes = classSnapshots
          .where((doc) => doc.exists && doc.data() != null)
          .map(
            (doc) => ClassModel.fromMap(
              doc.id,
              doc.data()!,
            ),
          )
          .toList();

      // Sort newest first
      classes.sort((a, b) {
        if (a.createdAt == null && b.createdAt == null) {
          return 0;
        }

        if (a.createdAt == null) return 1;
        if (b.createdAt == null) return -1;

        return b.createdAt!.compareTo(a.createdAt!);
      });

      return classes;
    });

    _subscription = stream.listen(
      (classes) {
        _classes = classes;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
onError: (error, stackTrace) {
  debugPrint('STUDENT CLASSES ERROR: $error');
  debugPrint('STACK TRACE: $stackTrace');

  _isLoading = false;

  if (error is FirebaseException) {
    _errorMessage =
        'Firebase Error: ${error.code}\n${error.message}';
  } else {
    _errorMessage = error.toString();
  }

  notifyListeners();
},
    );
  }

  Future<void> refresh() async {
    await _subscription?.cancel();

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _listenToStudentClasses();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
