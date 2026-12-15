/// Treino: título + lista ordenada de exercícios cadastrados (RN01).
///
/// Valores planejados por exercício (séries, repetições, carga) dependem
/// do Q6 e não foram incluídos: por enquanto o treino é só a lista.
class Workout {
  const Workout({
    required this.id,
    required this.title,
    this.exerciseIds = const [],
  });

  final String id;
  final String title;

  /// IDs dos exercícios, na ordem em que serão feitos. Sem repetição.
  final List<String> exerciseIds;

  int get exerciseCount => exerciseIds.length;

  Workout copyWith({String? title, List<String>? exerciseIds}) => Workout(
    id: id,
    title: title ?? this.title,
    exerciseIds: exerciseIds ?? this.exerciseIds,
  );
}
