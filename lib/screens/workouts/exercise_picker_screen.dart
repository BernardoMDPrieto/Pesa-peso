import 'package:material_ui/material_ui.dart';

import '../../data/exercises_repository.dart';
import '../../domain/exercise.dart';
import '../../media/exercise_media_service.dart';
import '../exercises/exercise_form_screen.dart';
import '../exercises/widgets/exercise_thumbnail.dart';

/// Escolha dos exercícios de um treino: pesquisa na biblioteca e marca
/// quantos quiser. Se não achar, cria o exercício ali mesmo (já marcado).
///
/// Devolve pelo `Navigator.pop` a lista de IDs marcados: os que já estavam
/// no treino mantêm a ordem e os novos entram no fim, na ordem do toque.
class ExercisePickerScreen extends StatefulWidget {
  const ExercisePickerScreen({
    super.key,
    required this.exercises,
    required this.mediaService,
    this.selectedIds = const [],
  });

  final ExercisesRepository exercises;
  final ExerciseMediaService mediaService;

  /// Exercícios que já estão no treino.
  final List<String> selectedIds;

  @override
  State<ExercisePickerScreen> createState() => _ExercisePickerScreenState();
}

class _ExercisePickerScreenState extends State<ExercisePickerScreen> {
  final _searchController = TextEditingController();
  late final List<String> _selected = List.of(widget.selectedIds);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggle(Exercise exercise) {
    setState(() {
      if (!_selected.remove(exercise.id)) _selected.add(exercise.id);
    });
  }

  Future<void> _createExercise() async {
    final created = await Navigator.of(context).push(
      MaterialPageRoute<Exercise>(
        builder: (_) => ExerciseFormScreen(
          exercises: widget.exercises,
          mediaService: widget.mediaService,
          initialName: _searchController.text,
        ),
      ),
    );
    if (created == null || !mounted) return;
    setState(() {
      if (!_selected.contains(created.id)) _selected.add(created.id);
    });
    // Mostra o exercício criado, já marcado.
    _searchController.text = created.name;
  }

  void _done() => Navigator.of(context).pop(List<String>.of(_selected));

  @override
  Widget build(BuildContext context) {
    final count = _selected.length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Escolher exercícios'),
        actions: [
          IconButton(
            tooltip: 'Novo exercício',
            icon: const Icon(Icons.add),
            onPressed: _createExercise,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SearchBar(
              controller: _searchController,
              hintText: 'Pesquisar por nome ou músculo',
              leading: const Icon(Icons.search),
              trailing: [
                ListenableBuilder(
                  listenable: _searchController,
                  builder: (context, _) => _searchController.text.isEmpty
                      ? const SizedBox.shrink()
                      : IconButton(
                          tooltip: 'Limpar pesquisa',
                          icon: const Icon(Icons.close),
                          onPressed: _searchController.clear,
                        ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: Listenable.merge([
                widget.exercises,
                _searchController,
              ]),
              builder: (context, _) {
                final results = widget.exercises.search(_searchController.text);
                if (results.isEmpty) {
                  return _NoResults(
                    query: _searchController.text.trim(),
                    onCreate: _createExercise,
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: results.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final exercise = results[i];
                    return _SelectableExerciseTile(
                      exercise: exercise,
                      position: _selected.indexOf(exercise.id) + 1,
                      onTap: () => _toggle(exercise),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            onPressed: _done,
            icon: const Icon(Icons.check),
            label: Text(switch (count) {
              0 => 'Concluir',
              1 => 'Concluir (1 exercício)',
              _ => 'Concluir ($count exercícios)',
            }),
          ),
        ),
      ),
    );
  }
}

class _SelectableExerciseTile extends StatelessWidget {
  const _SelectableExerciseTile({
    required this.exercise,
    required this.position,
    required this.onTap,
  });

  final Exercise exercise;

  /// Posição no treino (1, 2, …) ou 0 se não está marcado.
  final int position;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = position > 0;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      color: selected ? theme.colorScheme.secondaryContainer : null,
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(8, 4, 12, 4),
        leading: ExerciseThumbnail(exercise: exercise),
        title: Text(exercise.name, style: theme.textTheme.titleMedium),
        subtitle: Text(
          exercise.activation,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: selected
            ? CircleAvatar(
                radius: 14,
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
                child: Text(
                  '$position',
                  semanticsLabel:
                      '${exercise.name} selecionado, '
                      'posição $position',
                ),
              )
            : Icon(
                Icons.add_circle_outline,
                color: theme.colorScheme.onSurfaceVariant,
              ),
        onTap: onTap,
      ),
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults({required this.query, required this.onCreate});

  final String query;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 56, color: theme.colorScheme.outline),
            const SizedBox(height: 16),
            Text(
              query.isEmpty
                  ? 'Nenhum exercício cadastrado'
                  : 'Nenhum exercício encontrado',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              onPressed: onCreate,
              icon: const Icon(Icons.add),
              label: Text(query.isEmpty ? 'Criar exercício' : 'Criar "$query"'),
            ),
          ],
        ),
      ),
    );
  }
}
