import 'workout_session.dart';

/// O que o gráfico de evolução mostra (Q21 provisório: quatro métricas,
/// uma de cada vez).
enum ProgressMetric {
  /// Maior carga levantada numa série da sessão.
  maxLoad('Carga', 'Carga máxima', 'kg'),

  /// Maior 1RM estimado da sessão (fórmula de Epley).
  oneRepMax('1RM', '1RM estimado', 'kg'),

  /// Soma de carga × repetições de todas as séries da sessão.
  volume('Volume', 'Volume (carga × reps)', 'kg'),

  /// Mais repetições numa série da sessão (útil sem carga).
  maxReps('Reps', 'Repetições máximas', 'reps');

  const ProgressMetric(this.shortLabel, this.label, this.unit);

  final String shortLabel;
  final String label;
  final String unit;
}

/// 1RM estimado pela fórmula de Epley: carga × (1 + reps / 30).
/// Com 1 repetição, é a própria carga.
double estimatedOneRepMax(double load, int reps) =>
    reps <= 1 ? load : load * (1 + reps / 30);

/// Um exercício numa sessão: as séries feitas dele naquele dia.
class ExerciseHistoryEntry {
  const ExerciseHistoryEntry({required this.session, required this.sets});

  final WorkoutSession session;

  /// Séries deste exercício, na ordem em que foram feitas.
  final List<SessionSet> sets;

  DateTime get date => session.startedAt;

  double valueOf(ProgressMetric metric) => switch (metric) {
    ProgressMetric.maxLoad =>
      sets.map((s) => s.load).reduce((a, b) => a > b ? a : b),
    ProgressMetric.oneRepMax =>
      sets
          .map((s) => estimatedOneRepMax(s.load, s.reps))
          .reduce((a, b) => a > b ? a : b),
    ProgressMetric.volume => sets.fold(0.0, (sum, s) => sum + s.load * s.reps),
    ProgressMetric.maxReps =>
      sets.map((s) => s.reps).reduce((a, b) => a > b ? a : b).toDouble(),
  };

  /// Série com a maior carga (desempate: mais repetições).
  SessionSet get heaviestSet => sets.reduce(
    (a, b) => b.load > a.load || (b.load == a.load && b.reps > a.reps) ? b : a,
  );
}

/// Histórico do exercício, da sessão mais antiga para a mais recente.
List<ExerciseHistoryEntry> exerciseHistory(
  String exerciseId,
  Iterable<WorkoutSession> sessions,
) {
  final entries = [
    for (final session in sessions)
      if (session.sets.where((s) => s.exerciseId == exerciseId).toList()
          case final sets when sets.isNotEmpty)
        ExerciseHistoryEntry(session: session, sets: List.unmodifiable(sets)),
  ];
  entries.sort((a, b) => a.date.compareTo(b.date));
  return entries;
}

/// Métrica que faz sentido abrir primeiro: carga, a não ser que o exercício
/// nunca tenha sido feito com carga (ex.: barra fixa) — aí repetições.
ProgressMetric defaultMetricFor(List<ExerciseHistoryEntry> history) =>
    history.any((e) => e.sets.any((s) => s.load > 0))
    ? ProgressMetric.maxLoad
    : ProgressMetric.maxReps;
