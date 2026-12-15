/// Treino: título + lista de exercícios cadastrados (RN01).
///
/// Valores planejados por exercício dependem do Q6 e não foram incluídos.
class Workout {
  const Workout({
    required this.id,
    required this.title,
    this.exerciseIds = const [],
  });

  final String id;
  final String title;

  /// IDs dos exercícios, na ordem em que foram adicionados (ordem: Q7).
  final List<String> exerciseIds;

  int get exerciseCount => exerciseIds.length;
}
