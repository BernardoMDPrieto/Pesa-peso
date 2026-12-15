import 'package:flutter/foundation.dart';

import '../domain/workout.dart';

/// Repositório de treinos em memória.
///
/// Persistência (Q29) e stack de banco/estado (Q32) ainda não foram
/// definidas; esta classe isola a tela dessa decisão.
class WorkoutsRepository extends ChangeNotifier {
  WorkoutsRepository([List<Workout> initial = const []])
      : _workouts = List.of(initial);

  final List<Workout> _workouts;

  List<Workout> get all => List.unmodifiable(_workouts);

  void add(Workout workout) {
    _workouts.add(workout);
    notifyListeners();
  }
}
