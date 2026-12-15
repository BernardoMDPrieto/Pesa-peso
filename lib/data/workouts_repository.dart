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
  int _sequence = 0;

  /// Treinos na ordem em que foram criados.
  List<Workout> get all => List.unmodifiable(_workouts);

  Workout? byId(String id) {
    for (final workout in _workouts) {
      if (workout.id == id) return workout;
    }
    return null;
  }

  void add(Workout workout) {
    _workouts.add(workout);
    notifyListeners();
  }

  /// Cria um treino com título e exercícios (sem repetição, na ordem dada).
  Workout create({required String title, required List<String> exerciseIds}) {
    final created = Workout(
      id: 'w${DateTime.now().microsecondsSinceEpoch}-${_sequence++}',
      title: title.trim(),
      exerciseIds: List.unmodifiable(exerciseIds.toSet()),
    );
    add(created);
    return created;
  }

  void update(Workout workout) {
    final index = _workouts.indexWhere((w) => w.id == workout.id);
    if (index < 0) return;
    _workouts[index] = workout.copyWith(
      title: workout.title.trim(),
      exerciseIds: List.unmodifiable(workout.exerciseIds.toSet()),
    );
    notifyListeners();
  }

  // Q9 (efeito no histórico) ainda em aberto: hoje não há sessões gravadas.
  Workout? remove(String id) {
    final index = _workouts.indexWhere((w) => w.id == id);
    if (index < 0) return null;
    final removed = _workouts.removeAt(index);
    notifyListeners();
    return removed;
  }
}
