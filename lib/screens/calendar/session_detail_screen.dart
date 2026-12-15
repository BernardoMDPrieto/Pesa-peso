import 'package:material_ui/material_ui.dart';

import '../../data/exercises_repository.dart';
import '../../domain/muscle_group.dart';
import '../../domain/workout_session.dart';
import '../session/workout_session_screen.dart' show formatLoad;
import '../widgets/muscle_map.dart';
import 'date_labels.dart';

/// Treino feito num dia: horário, duração, músculos treinados e as séries
/// de cada exercício.
class SessionDetailScreen extends StatelessWidget {
  const SessionDetailScreen({
    super.key,
    required this.session,
    required this.exercises,
  });

  final WorkoutSession session;
  final ExercisesRepository exercises;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Séries agrupadas por exercício, na ordem em que foram feitas.
    final setsByExercise = <String, List<SessionSet>>{};
    for (final set in session.sets) {
      setsByExercise.putIfAbsent(set.exerciseId, () => []).add(set);
    }
    final trained = <MuscleGroup, int>{};
    setsByExercise.forEach((id, sets) {
      for (final muscle in exercises.byId(id)?.muscles ?? const {}) {
        trained.update(
          muscle,
          (n) => n + sets.length,
          ifAbsent: () => sets.length,
        );
      }
    });
    final started = session.startedAt;

    return Scaffold(
      appBar: AppBar(title: Text(session.workoutTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(
            '${weekdayLong(started)}, ${fullDate(started)}',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            '${timeOfDay(started)} – ${timeOfDay(session.finishedAt)} · '
            '${shortDuration(session.duration)} · '
            '${_plural(session.sets.length, 'série', 'séries')}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Músculos treinados',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  MuscleMap(selected: trained.keys.toSet(), maxWidth: 300),
                  const SizedBox(height: 8),
                  if (trained.isEmpty)
                    Text(
                      'Os exercícios deste treino não têm músculos '
                      'marcados.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    )
                  else
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final m in MuscleGroup.sorted(trained.keys))
                          Chip(
                            visualDensity: VisualDensity.compact,
                            label: Text(
                              '${m.label} · '
                              '${_plural(trained[m]!, 'série', 'séries')}',
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          for (final entry in setsByExercise.entries) ...[
            const SizedBox(height: 12),
            _ExerciseSetsCard(
              name: exercises.byId(entry.key)?.name ?? 'Exercício excluído',
              sets: entry.value,
            ),
          ],
        ],
      ),
    );
  }
}

String _plural(int n, String one, String many) =>
    n == 1 ? '1 $one' : '$n $many';

class _ExerciseSetsCard extends StatelessWidget {
  const _ExerciseSetsCard({required this.name, required this.sets});

  final String name;
  final List<SessionSet> sets;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final (i, set) in sets.indexed)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    SizedBox(
                      width: 28,
                      child: Text(
                        '${i + 1}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        set.load == 0
                            ? 'Peso do corpo × ${set.reps}'
                            : '${formatLoad(set.load)} kg × ${set.reps}',
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
