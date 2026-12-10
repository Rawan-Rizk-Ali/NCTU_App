import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:nctu_app/features/Class%20Management/domain/use_cases/watch_class_usecase.dart';
import '../../domain/entities/class_entity.dart';

class ClassDetailsProvider extends ChangeNotifier {
  StreamSubscription<ClassEntity?>? _subscription;
  ClassEntity _class;

  ClassDetailsProvider({
    required ClassEntity initial,
    required WatchClassUseCase watchClass,
  }) : _class = initial {
    _subscription = watchClass(initial.id).listen(
      (updated) {
        if (updated == null) return;
        _class = updated;
        notifyListeners();
      },
      onError: (_) {},
    );
  }

  ClassEntity get classEntity => _class;

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}