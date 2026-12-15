import 'package:flutter/foundation.dart';

import '../domain/workout.dart';
import 'database/app_database.dart';
import 'database/write_queue.dart';

/// Treinos do usuário.
///
/// Mantém a lista em memória (as telas leem na hora) e, com [database],
/// grava cada mudança no banco do aparelho. Sem banco (testes), fica só em
/// memória.
class WorkoutsRepository extends ChangeNotifier {
  WorkoutsRepository([List<Workout> initial = const [], this.database])
    : _workouts = List.of(initial);

  final AppDatabase? database;
  final _writes = WriteQueue();
  final List<Workout> _workouts;
  int _sequence = 0;

  /// Completa quando as mudanças já foram gravadas no banco.
  Future<void> flush() => _writes.flush();

  void _persist(String description, Future<void> Function(AppDatabase) write) {
    final db = database;
    if (db != null) _writes.add(description, () => write(db));
  }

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
    _persist('o treino', (db) => db.saveWorkout(workout));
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
    final updated = workout.copyWith(
      title: workout.title.trim(),
      exerciseIds: List.unmodifiable(workout.exerciseIds.toSet()),
    );
    _workouts[index] = updated;
    notifyListeners();
    _persist('o treino', (db) => db.saveWorkout(updated));
  }

  /// Exclui o treino. As sessões feitas com ele continuam no histórico
  /// (Q9 provisório).
  Workout? remove(String id) {
    final index = _workouts.indexWhere((w) => w.id == id);
    if (index < 0) return null;
    final removed = _workouts.removeAt(index);
    notifyListeners();
    _persist('a exclusão do treino', (db) => db.deleteWorkout(id));
    return removed;
  }
}
