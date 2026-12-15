import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../../domain/exercise.dart';
import '../../../domain/exercise_media.dart';

/// Miniatura quadrada do exercício para listas.
///
/// Exercícios do catálogo usam o JPG estático (leve) em vez do GIF, para a
/// lista não animar centenas de GIFs ao mesmo tempo.
class ExerciseThumbnail extends StatelessWidget {
  const ExerciseThumbnail({super.key, required this.exercise, this.size = 56});

  final Exercise exercise;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final cacheSize = (size * MediaQuery.devicePixelRatioOf(context)).round();

    Widget fallback(IconData icon) => ColoredBox(
          color: colors.surfaceContainerHighest,
          child: Icon(icon, color: colors.onSurfaceVariant),
        );

    final media = exercise.media;
    final thumbnail = exercise.thumbnailAsset;
    final Widget child;
    if (thumbnail != null) {
      child = Image.asset(
        thumbnail,
        fit: BoxFit.cover,
        cacheWidth: cacheSize,
        errorBuilder: (_, _, _) => fallback(Icons.fitness_center),
      );
    } else if (media == null) {
      child = fallback(Icons.fitness_center);
    } else if (media.type == MediaType.video) {
      child = fallback(Icons.play_circle_outline);
    } else {
      child = Image(
        image: ResizeImage(
          media.isAsset
              ? AssetImage(media.path) as ImageProvider
              : FileImage(File(media.path)),
          width: cacheSize,
        ),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback(Icons.broken_image_outlined),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox.square(dimension: size, child: child),
    );
  }
}
