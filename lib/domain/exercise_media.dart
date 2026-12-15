/// Tipo da mídia da execução de um exercício (Q2).
enum MediaType { image, gif, video }

/// Mídia da execução: um GIF do catálogo (asset) ou um arquivo do usuário.
class ExerciseMedia {
  const ExerciseMedia({
    required this.type,
    required this.path,
    this.isAsset = false,
  });

  final MediaType type;

  /// Caminho do asset (catálogo) ou do arquivo no aparelho (usuário).
  final String path;

  /// `true` para mídia do catálogo, embutida no app.
  final bool isAsset;

  /// `true` para arquivo salvo pelo usuário, que ocupa espaço no aparelho.
  bool get isUserFile => !isAsset;

  @override
  bool operator ==(Object other) =>
      other is ExerciseMedia &&
      other.type == type &&
      other.path == path &&
      other.isAsset == isAsset;

  @override
  int get hashCode => Object.hash(type, path, isAsset);
}
