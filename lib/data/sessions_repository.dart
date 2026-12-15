import 'package:flutter/foundation.dart';

import '../domain/workout_session.dart';
import 'database/app_database.dart';
import 'database/write_queue.dart';

/// Sessões finalizadas (histórico de treinos).
///
/// Mantém a lista em memória (as telas leem na hora) e, com [database],
/// grava cada sessão no banco do aparelho. Sem banco (testes), fica só em
/// memória.
class SessionsRepository extends ChangeNotifier {
  SessionsRepository([List<WorkoutSession> initial = const [], this.database])
    : _sessions = List.of(initial);

  final AppDatabase? database;
  final _writes = WriteQueue();
  final List<WorkoutSession> _sessions;
  int _sequence = 0;

  /// Completa quando as mudanças já foram gravadas no banco.
  Future<void> flush() => _writes.flush();

  /// Sessões da mais antiga para a mais recente.
  List<WorkoutSession> get all => List.unmodifiable(_sessions);

  WorkoutSession save({
    required String workoutId,
    required String workoutTitle,
    required DateTime startedAt,
    required DateTime finishedAt,
    required List<SessionSet> sets,
  }) {
    final session = WorkoutSession(
      id: 's${DateTime.now().microsecondsSinceEpoch}-${_sequence++}',
      workoutId: workoutId,
      workoutTitle: workoutTitle,
      startedAt: startedAt,
      finishedAt: finishedAt,
      sets: List.unmodifiable(sets),
    );
    _sessions
      ..add(session)
      ..sort((a, b) => a.startedAt.compareTo(b.startedAt));
    notifyListeners();
    final db = database;
    if (db != null) {
      _writes.add('o treino feito', () => db.saveSession(session));
    }
    return session;
  }

  /// Séries do exercício na sessão mais recente em que ele foi feito, para
  /// sugerir carga e repetições no próximo treino.
  List<SessionSet> lastSetsOf(String exerciseId) {
    for (final session in _sessions.reversed) {
      final sets = session.sets
          .where((s) => s.exerciseId == exerciseId)
          .toList();
      if (sets.isNotEmpty) return sets;
    }
    return const [];
  }
}
