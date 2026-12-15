import 'package:material_ui/material_ui.dart';

import '../../data/exercises_repository.dart';
import '../../data/sessions_repository.dart';
import '../../data/workouts_repository.dart';
import '../../domain/workout.dart';
import '../../domain/workout_session.dart';
import '../../media/exercise_media_service.dart';
import '../session/workout_session_screen.dart';
import 'workout_form_screen.dart';

/// 4.1 Treinos (lista): exibe os treinos, permite criar, editar, excluir
/// e selecionar um treino para iniciá-lo.
class WorkoutsScreen extends StatelessWidget {
  const WorkoutsScreen({
    super.key,
    required this.workouts,
    required this.exercises,
    required this.sessions,
    required this.mediaService,
  });

  final WorkoutsRepository workouts;
  final ExercisesRepository exercises;
  final SessionsRepository sessions;
  final ExerciseMediaService mediaService;

  /// 4.2 Criar ([workout] nulo) ou editar treino.
  void _openForm(BuildContext context, {Workout? workout}) {
    Navigator.of(context).push(
      MaterialPageRoute<Workout>(
        builder: (_) => WorkoutFormScreen(
          workouts: workouts,
          exercises: exercises,
          mediaService: mediaService,
          workout: workout,
        ),
      ),
    );
  }

  Future<void> _delete(BuildContext context, Workout workout) async {
    if (await confirmDeleteWorkout(context, workout)) {
      workouts.remove(workout.id);
    }
  }

  /// Quantos exercícios do treino ainda existem na biblioteca.
  int _exerciseCount(Workout workout) =>
      workout.exerciseIds.where((id) => exercises.byId(id) != null).length;

  /// 4.5 Execução de treino.
  Future<void> _startWorkout(BuildContext context, Workout workout) async {
    final messenger = ScaffoldMessenger.of(context);
    final session = await Navigator.of(context).push(
      MaterialPageRoute<WorkoutSession>(
        builder: (_) => WorkoutSessionScreen(
          workout: workout,
          exercises: exercises,
          sessions: sessions,
        ),
      ),
    );
    if (session == null) return;
    final count = session.sets.length;
    messenger.showSnackBar(SnackBar(
      content: Text('Treino salvo: ${count == 1 ? '1 série' : '$count séries'} '
          'em ${formatElapsed(session.duration)}.'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Treinos')),
      floatingActionButton: FloatingActionButton.extended(
        // As abas ficam num IndexedStack: cada FAB precisa de tag própria.
        heroTag: 'fab-workouts',
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Novo treino'),
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([workouts, exercises]),
        builder: (context, _) {
          final items = workouts.all;
          if (items.isEmpty) return const _EmptyList();
          return ListView.separated(
            // Espaço para o FAB não cobrir o último item.
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, i) => _WorkoutTile(
              workout: items[i],
              exerciseCount: _exerciseCount(items[i]),
              onStart: () => _startWorkout(context, items[i]),
              onEdit: () => _openForm(context, workout: items[i]),
              onDelete: () => _delete(context, items[i]),
            ),
          );
        },
      ),
    );
  }
}

enum _WorkoutAction { edit, delete }

class _WorkoutTile extends StatelessWidget {
  const _WorkoutTile({
    required this.workout,
    required this.exerciseCount,
    required this.onStart,
    required this.onEdit,
    required this.onDelete,
  });

  final Workout workout;
  final int exerciseCount;
  final VoidCallback onStart;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final count = exerciseCount;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
        title: Text(
          workout.title,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        // Q10: título + quantidade de exercícios.
        subtitle: Text(count == 1 ? '1 exercício' : '$count exercícios'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton.filledTonal(
              tooltip: 'Iniciar ${workout.title}',
              icon: const Icon(Icons.play_arrow),
              onPressed: onStart,
            ),
            PopupMenuButton<_WorkoutAction>(
              tooltip: 'Opções de ${workout.title}',
              onSelected: (action) => switch (action) {
                _WorkoutAction.edit => onEdit(),
                _WorkoutAction.delete => onDelete(),
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: _WorkoutAction.edit,
                  child: ListTile(
                    leading: Icon(Icons.edit_outlined),
                    title: Text('Editar'),
                  ),
                ),
                PopupMenuItem(
                  value: _WorkoutAction.delete,
                  child: ListTile(
                    leading: Icon(Icons.delete_outline),
                    title: Text('Excluir'),
                  ),
                ),
              ],
            ),
          ],
        ),
        onTap: onStart,
      ),
    );
  }
}

class _EmptyList extends StatelessWidget {
  const _EmptyList();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.list_alt, size: 56, color: theme.colorScheme.outline),
            const SizedBox(height: 16),
            Text('Nenhum treino criado', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              'Toque em "Novo treino" para montar o seu primeiro.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
