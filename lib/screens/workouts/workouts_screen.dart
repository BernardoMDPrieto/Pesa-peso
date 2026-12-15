import 'package:material_ui/material_ui.dart';

import '../../data/workouts_repository.dart';
import '../../domain/workout.dart';
import '../coming_soon_screen.dart';

/// 4.1 Treinos (lista): exibe os treinos, permite criar um novo
/// e selecionar um treino para iniciá-lo.
class WorkoutsScreen extends StatelessWidget {
  const WorkoutsScreen({super.key, required this.workouts});

  final WorkoutsRepository workouts;

  void _createWorkout(BuildContext context) {
    // 4.2 Criar treino: próxima etapa.
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => const ComingSoonScreen(
        title: 'Novo treino',
        icon: Icons.edit_note,
        message: 'A criação de treinos será construída na próxima etapa.',
      ),
    ));
  }

  void _startWorkout(BuildContext context, Workout workout) {
    // 4.5 Execução de treino: próxima etapa.
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => ComingSoonScreen(
        title: workout.title,
        icon: Icons.timer_outlined,
        message: 'A execução do treino será construída na próxima etapa.',
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Treinos')),
      floatingActionButton: FloatingActionButton.extended(
        // As abas ficam num IndexedStack: cada FAB precisa de tag própria.
        heroTag: 'fab-workouts',
        onPressed: () => _createWorkout(context),
        icon: const Icon(Icons.add),
        label: const Text('Novo treino'),
      ),
      body: ListenableBuilder(
        listenable: workouts,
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
              onStart: () => _startWorkout(context, items[i]),
            ),
          );
        },
      ),
    );
  }
}

class _WorkoutTile extends StatelessWidget {
  const _WorkoutTile({required this.workout, required this.onStart});

  final Workout workout;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final count = workout.exerciseCount;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        title: Text(workout.title,
            style: Theme.of(context).textTheme.titleMedium),
        // Q10: título + quantidade de exercícios.
        subtitle: Text(count == 1 ? '1 exercício' : '$count exercícios'),
        trailing: IconButton.filledTonal(
          tooltip: 'Iniciar ${workout.title}',
          icon: const Icon(Icons.play_arrow),
          onPressed: onStart,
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
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
