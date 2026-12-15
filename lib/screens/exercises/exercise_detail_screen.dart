import 'package:material_ui/material_ui.dart';

import '../../data/exercises_repository.dart';
import '../../data/sessions_repository.dart';
import '../../domain/exercise.dart';
import '../../media/exercise_media_service.dart';
import '../widgets/muscle_map.dart';
import 'exercise_form_screen.dart';
import 'widgets/exercise_media_view.dart';
import 'widgets/exercise_progress_section.dart';

/// Detalhe do exercício (4.4): mídia da execução, evolução de carga
/// (gráfico e histórico), ativação, músculos e descrição.
class ExerciseDetailScreen extends StatelessWidget {
  const ExerciseDetailScreen({
    super.key,
    required this.exercises,
    required this.sessions,
    required this.mediaService,
    required this.exerciseId,
    this.clock = DateTime.now,
  });

  final ExercisesRepository exercises;
  final SessionsRepository sessions;
  final ExerciseMediaService mediaService;
  final String exerciseId;

  /// Relógio para o filtro de período (substituível nos testes).
  final DateTime Function() clock;

  Future<void> _edit(BuildContext context, Exercise exercise) async {
    await Navigator.of(context).push(MaterialPageRoute<Exercise>(
      builder: (_) => ExerciseFormScreen(
        exercises: exercises,
        mediaService: mediaService,
        exercise: exercise,
      ),
    ));
    // Excluído na edição: não há mais o que mostrar.
    if (context.mounted && exercises.byId(exerciseId) == null) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: exercises,
      builder: (context, _) {
        final exercise = exercises.byId(exerciseId);
        if (exercise == null) return const Scaffold();
        final theme = Theme.of(context);
        final media = exercise.media;

        return Scaffold(
          appBar: AppBar(
            title: Text(exercise.name),
            actions: [
              IconButton(
                tooltip: 'Editar exercício',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => _edit(context, exercise),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              if (media != null) ...[
                ExerciseMediaView(media: media),
                const SizedBox(height: 24),
              ],
              // 4.4 Evolução de carga.
              Text('Evolução',
                  style: theme.textTheme.titleSmall
                      ?.copyWith(color: theme.colorScheme.primary)),
              const SizedBox(height: 8),
              ExerciseProgressSection(
                exerciseId: exerciseId,
                sessions: sessions,
                clock: clock,
              ),
              const SizedBox(height: 24),
              _Section(title: 'Ativação', text: exercise.activation),
              const SizedBox(height: 24),
              Text('Músculos trabalhados',
                  style: theme.textTheme.titleSmall
                      ?.copyWith(color: theme.colorScheme.primary)),
              const SizedBox(height: 8),
              if (exercise.muscles.isNotEmpty) ...[
                MuscleMap(selected: exercise.muscles),
                const SizedBox(height: 8),
              ],
              MuscleChips(
                selected: exercise.muscles,
                emptyText: 'Nenhum músculo marcado. Edite o exercício '
                    'para marcar no mapa do corpo.',
              ),
              const SizedBox(height: 24),
              _Section(
                title: 'Descrição',
                text: exercise.hasDescription
                    ? exercise.description
                    : 'Sem descrição.',
                muted: !exercise.hasDescription,
              ),
              if (!exercise.isBuiltIn) ...[
                const SizedBox(height: 24),
                Row(
                  children: [
                    Icon(Icons.person_outline,
                        size: 18, color: theme.colorScheme.primary),
                    const SizedBox(width: 8),
                    Text('Criado por você', style: theme.textTheme.bodySmall),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.text, this.muted = false});

  final String title;
  final String text;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: theme.textTheme.titleSmall
                ?.copyWith(color: theme.colorScheme.primary)),
        const SizedBox(height: 4),
        Text(
          text,
          style: theme.textTheme.bodyLarge?.copyWith(
              color: muted ? theme.colorScheme.onSurfaceVariant : null),
        ),
      ],
    );
  }
}
