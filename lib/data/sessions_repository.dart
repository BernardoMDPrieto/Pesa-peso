import 'package:flutter/foundation.dart';

import '../domain/workout_session.dart';

/// Sessões finalizadas, em memória.
///
/// Persistência (Q29) ainda não foi definida; esta classe isola as telas
/// dessa decisão.
class SessionsRepository extends ChangeNotifier {
  SessionsRepository([List<WorkoutSession> initial = const []])
    : _sessions = List.of(initial);

  final List<WorkoutSession> _sessions;
  int _sequence = 0;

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
