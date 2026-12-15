import 'exercise_media.dart';
import 'muscle_group.dart';

/// Exercício da biblioteca do usuário (RN02).
///
/// Q1: "atuações" = ativação (músculos ativados, texto livre) + descrição.
/// Q2: a mídia da execução (imagem, GIF ou vídeo) é opcional, uma por
/// exercício. A descrição também é opcional (string vazia).
class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.activation,
    this.description = '',
    this.muscles = const {},
    this.media,
    this.thumbnailAsset,
    this.isBuiltIn = false,
  });

  final String id;
  final String name;

  /// Músculos ativados pelo exercício (ex.: "Peitoral maior, tríceps").
  final String activation;

  /// Como executar o exercício; vazia quando o usuário não informou.
  final String description;

  /// Músculos que o exercício trabalha, marcados no mapa do corpo. Vazio
  /// quando o usuário não marcou nenhum.
  final Set<MuscleGroup> muscles;

  /// Mídia da execução; `null` quando o exercício não tem mídia.
  final ExerciseMedia? media;

  /// Miniatura estática do catálogo, usada na lista no lugar do GIF.
  final String? thumbnailAsset;

  /// `true` quando o exercício veio do catálogo do app (Q3).
  final bool isBuiltIn;

  bool get hasDescription => description.trim().isNotEmpty;

  /// Copia o exercício. Passe [removeMedia] para ficar sem mídia.
  ///
  /// A miniatura do catálogo só vale para a mídia original: trocar ou
  /// remover a mídia também descarta a miniatura.
  Exercise copyWith({
    String? name,
    String? activation,
    String? description,
    Set<MuscleGroup>? muscles,
    ExerciseMedia? media,
    bool removeMedia = false,
  }) {
    final newMedia = removeMedia ? null : (media ?? this.media);
    return Exercise(
      id: id,
      name: name ?? this.name,
      activation: activation ?? this.activation,
      description: description ?? this.description,
      muscles: muscles ?? this.muscles,
      media: newMedia,
      thumbnailAsset: newMedia == this.media ? thumbnailAsset : null,
      isBuiltIn: isBuiltIn,
    );
  }
}
