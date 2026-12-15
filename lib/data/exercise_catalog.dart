import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../domain/exercise.dart';
import '../domain/exercise_media.dart';
import '../domain/muscle_group.dart';

/// Catálogo de exercícios que vem com o app (Q3), gerado a partir do
/// exercises-dataset por `tool/build_exercise_catalog.dart`.
///
/// Nomes, ativação e descrição estão em inglês, como no dataset.
abstract final class ExerciseCatalog {
  static const String catalogAsset = 'assets/exercises/catalog.json';
  static const String gifsDirectory = 'assets/exercises/gifs/';
  static const String thumbsDirectory = 'assets/exercises/thumbs/';

  /// Crédito exigido pelo dono das imagens e GIFs do catálogo.
  static const String mediaAttribution =
      '© Gym visual — https://gymvisual.com/';

  static Future<List<Exercise>> load(AssetBundle bundle) async {
    final json = await bundle.loadString(catalogAsset);
    return compute(parse, json);
  }

  static List<Exercise> parse(String json) {
    final records = (jsonDecode(json) as List).cast<Map<String, dynamic>>();
    return [
      for (final record in records)
        Exercise(
          id: record['id'] as String,
          name: record['name'] as String,
          activation: record['activation'] as String,
          description: record['description'] as String? ?? '',
          muscles: Set.unmodifiable({
            for (final name in (record['muscles'] as List? ?? const []))
              ?MuscleGroup.byName(name as String),
          }),
          media: record['gif'] == null
              ? null
              : ExerciseMedia(
                  type: MediaType.gif,
                  path: '$gifsDirectory${record['gif']}',
                  isAsset: true,
                ),
          thumbnailAsset: record['thumb'] == null
              ? null
              : '$thumbsDirectory${record['thumb']}',
          isBuiltIn: true,
        ),
    ];
  }
}
