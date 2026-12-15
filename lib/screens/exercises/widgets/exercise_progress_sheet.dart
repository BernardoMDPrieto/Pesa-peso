import 'package:material_ui/material_ui.dart';

import '../../../data/sessions_repository.dart';
import '../../../domain/exercise.dart';
import 'exercise_progress_section.dart';
import 'exercise_thumbnail.dart';

/// Atalho para a evolução do exercício sem sair da tela atual (ex.: durante
/// o treino): abre por cima uma folha com destaques, gráfico e histórico.
Future<void> showExerciseProgressSheet(
  BuildContext context, {
  required Exercise exercise,
  required SessionsRepository sessions,
  DateTime Function() clock = DateTime.now,
  String? note,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.4,
      maxChildSize: 1,
      builder: (context, scrollController) {
        final theme = Theme.of(context);
        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: [
            Row(
              children: [
                ExerciseThumbnail(exercise: exercise, size: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Evolução',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      Text(exercise.name, style: theme.textTheme.titleLarge),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Fechar',
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            if (note != null) ...[
              const SizedBox(height: 8),
              Text(
                note,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 16),
            ExerciseProgressSection(
              exerciseId: exercise.id,
              sessions: sessions,
              clock: clock,
            ),
          ],
        );
      },
    ),
  );
}
