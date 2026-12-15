/// Grupos musculares do mapa do corpo (pacote `muscle_selector`).
///
/// [mapKey] é o nome do grupo no SVG do pacote (alguns têm grafia própria,
/// como `harmstrings`); [label] é o nome exibido no app.
///
/// Dart puro (sem Flutter) para poder ser usado também pelas ferramentas
/// em `tool/`.
enum MuscleGroup {
  neck('neck', 'Pescoço'),
  trapezius('trapezius', 'Trapézio'),
  shoulders('shoulders', 'Ombros'),
  chest('chest', 'Peitoral'),
  biceps('biceps', 'Bíceps'),
  triceps('triceps', 'Tríceps'),
  forearms('forearm', 'Antebraços'),
  abs('abs', 'Abdômen'),
  obliques('obliques', 'Oblíquos'),
  upperBack('upper_back', 'Costas (parte alta)'),
  lats('lats', 'Dorsais'),
  lowerBack('lower_back', 'Lombar'),
  glutes('glutes', 'Glúteos'),
  abductors('abductor', 'Abdutores'),
  adductors('adductors', 'Adutores'),
  quads('quads', 'Quadríceps'),
  hamstrings('harmstrings', 'Posteriores da coxa'),
  calves('calves', 'Panturrilhas');

  const MuscleGroup(this.mapKey, this.label);

  final String mapKey;
  final String label;

  /// Grupo de um caminho do SVG (ex.: `chest1`, `upper_back2`, `neck`);
  /// `null` para o contorno do corpo ou um id desconhecido.
  static MuscleGroup? fromMapId(String id) {
    final key = id.replaceFirst(RegExp(r'\d+$'), '');
    for (final group in values) {
      if (group.mapKey == key) return group;
    }
    return null;
  }

  /// Grupo pelo [name] do enum (como é salvo no catálogo); `null` se não
  /// existir.
  static MuscleGroup? byName(String name) {
    for (final group in values) {
      if (group.name == name) return group;
    }
    return null;
  }

  /// Grupos em ordem fixa (de cima para baixo no corpo), para exibir.
  static List<MuscleGroup> sorted(Iterable<MuscleGroup> groups) {
    final set = groups.toSet();
    return [
      for (final g in values)
        if (set.contains(g)) g,
    ];
  }
}
