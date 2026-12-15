/// Série feita numa sessão: carga × repetições de um exercício (RN04).
class SessionSet {
  const SessionSet({
    required this.exerciseId,
    required this.load,
    required this.reps,
  });

  final String exerciseId;

  /// Carga em kg (Q20 provisório: só kg, aceita decimais; 0 = peso do corpo).
  final double load;
  final int reps;
}

/// Sessão: uma execução real de um treino, do início à finalização (RN03).
class WorkoutSession {
  const WorkoutSession({
    required this.id,
    required this.workoutId,
    required this.workoutTitle,
    required this.startedAt,
    required this.finishedAt,
    required this.sets,
  });

  final String id;
  final String workoutId;

  /// Título no momento do treino: o histórico não muda se o treino for
  /// renomeado ou excluído (Q9).
  final String workoutTitle;
  final DateTime startedAt;
  final DateTime finishedAt;

  /// Séries concluídas, na ordem dos exercícios e das séries.
  final List<SessionSet> sets;

  Duration get duration => finishedAt.difference(startedAt);
}
