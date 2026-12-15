import 'package:material_ui/material_ui.dart';

import '../../data/exercise_catalog.dart';
import '../../data/exercises_repository.dart';
import '../../data/sessions_repository.dart';
import '../../domain/exercise.dart';
import '../../media/exercise_media_service.dart';
import 'exercise_detail_screen.dart';
import 'exercise_form_screen.dart';
import 'widgets/exercise_thumbnail.dart';

/// 4.3 Exercícios: biblioteca pesquisável (catálogo + do usuário), com
/// detalhe, criação e edição.
class ExercisesScreen extends StatefulWidget {
  const ExercisesScreen({
    super.key,
    required this.exercises,
    required this.sessions,
    required this.mediaService,
  });

  final ExercisesRepository exercises;
  final SessionsRepository sessions;
  final ExerciseMediaService mediaService;

  @override
  State<ExercisesScreen> createState() => _ExercisesScreenState();
}

class _ExercisesScreenState extends State<ExercisesScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openForm({String initialName = ''}) {
    Navigator.of(context).push(MaterialPageRoute<Exercise>(
      builder: (_) => ExerciseFormScreen(
        exercises: widget.exercises,
        mediaService: widget.mediaService,
        initialName: initialName,
      ),
    ));
  }

  void _openDetail(Exercise exercise) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => ExerciseDetailScreen(
        exercises: widget.exercises,
        sessions: widget.sessions,
        mediaService: widget.mediaService,
        exerciseId: exercise.id,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Exercícios')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-exercises',
        onPressed: () => _openForm(initialName: _searchController.text),
        icon: const Icon(Icons.add),
        label: const Text('Novo exercício'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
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
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
            child: Text(
              'Imagens do catálogo: ${ExerciseCatalog.mediaAttribution}',
              style: theme.textTheme.labelSmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable:
                  Listenable.merge([widget.exercises, _searchController]),
              builder: (context, _) {
                final results =
                    widget.exercises.search(_searchController.text);
                if (results.isEmpty) {
                  return _NoResults(
                    query: _searchController.text.trim(),
                    onCreate: () =>
                        _openForm(initialName: _searchController.text),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                  itemCount: results.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) => _ExerciseTile(
                    exercise: results[i],
                    onTap: () => _openDetail(results[i]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ExerciseTile extends StatelessWidget {
  const _ExerciseTile({required this.exercise, required this.onTap});

  final Exercise exercise;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(8, 4, 16, 4),
        leading: ExerciseThumbnail(exercise: exercise),
        title: Text(exercise.name, style: theme.textTheme.titleMedium),
        subtitle: Text(
          exercise.activation,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: exercise.isBuiltIn
            ? null
            : Tooltip(
                message: 'Criado por você',
                child: Icon(Icons.person_outline,
                    color: theme.colorScheme.primary),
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
