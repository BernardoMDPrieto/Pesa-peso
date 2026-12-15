import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

import '../../data/exercises_repository.dart';
import '../../data/workouts_repository.dart';
import '../../domain/exercise.dart';
import '../../domain/workout.dart';
import '../../media/exercise_media_service.dart';
import '../exercises/widgets/exercise_thumbnail.dart';
import 'exercise_picker_screen.dart';

/// 4.2 Criar / editar treino: título + lista ordenada de exercícios da
/// biblioteca (sem repetição). Título obrigatório e pelo menos um exercício.
class WorkoutFormScreen extends StatefulWidget {
  const WorkoutFormScreen({
    super.key,
    required this.workouts,
    required this.exercises,
    required this.mediaService,
    this.workout,
  });

  final WorkoutsRepository workouts;
  final ExercisesRepository exercises;
  final ExerciseMediaService mediaService;

  /// Treino a editar; `null` para criar um novo.
  final Workout? workout;

  @override
  State<WorkoutFormScreen> createState() => _WorkoutFormScreenState();
}

class _WorkoutFormScreenState extends State<WorkoutFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController = TextEditingController(
    text: widget.workout?.title ?? '',
  );
  late List<String> _exerciseIds = List.of(widget.workout?.exerciseIds ?? []);
  bool _showMissingExercises = false;
  bool _finished = false;

  bool get _isEditing => widget.workout != null;

  bool get _hasChanges =>
      _titleController.text.trim() != (widget.workout?.title ?? '') ||
      !listEquals(_exerciseIds, widget.workout?.exerciseIds ?? const []);

  @override
  void initState() {
    super.initState();
    _titleController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  /// Exercícios do treino que ainda existem na biblioteca (um exercício
  /// pode ter sido excluído depois de entrar no treino).
  List<Exercise> get _resolvedExercises => [
    for (final id in _exerciseIds) ?widget.exercises.byId(id),
  ];

  Future<void> _pickExercises() async {
    final picked = await Navigator.of(context).push(
      MaterialPageRoute<List<String>>(
        builder: (_) => ExercisePickerScreen(
          exercises: widget.exercises,
          mediaService: widget.mediaService,
          selectedIds: [for (final e in _resolvedExercises) e.id],
        ),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _exerciseIds = picked;
      if (picked.isNotEmpty) _showMissingExercises = false;
    });
  }

  /// [newIndex] já vem ajustado pela remoção do item em [oldIndex].
  void _reorder(int oldIndex, int newIndex) {
    setState(() {
      final ids = [for (final e in _resolvedExercises) e.id];
      ids.insert(newIndex, ids.removeAt(oldIndex));
      _exerciseIds = ids;
    });
  }

  void _removeExercise(String id) =>
      setState(() => _exerciseIds = List.of(_exerciseIds)..remove(id));

  void _save() {
    final titleOk = _formKey.currentState!.validate();
    final exerciseIds = [for (final e in _resolvedExercises) e.id];
    if (exerciseIds.isEmpty) setState(() => _showMissingExercises = true);
    if (!titleOk || exerciseIds.isEmpty) return;

    final original = widget.workout;
    final Workout saved;
    if (original == null) {
      saved = widget.workouts.create(
        title: _titleController.text,
        exerciseIds: exerciseIds,
      );
    } else {
      saved = original.copyWith(
        title: _titleController.text.trim(),
        exerciseIds: exerciseIds,
      );
      widget.workouts.update(saved);
    }
    _finished = true;
    Navigator.of(context).pop(saved);
  }

  Future<void> _delete() async {
    final confirmed = await confirmDeleteWorkout(context, widget.workout!);
    if (!confirmed || !mounted) return;
    widget.workouts.remove(widget.workout!.id);
    _finished = true;
    Navigator.of(context).pop();
  }

  Future<void> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Descartar alterações?'),
        content: const Text('O que você fez neste treino não será salvo.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Continuar editando'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Descartar'),
          ),
        ],
      ),
    );
    if (discard != true || !mounted) return;
    _finished = true;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: _finished || !_hasChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isEditing ? 'Editar treino' : 'Novo treino'),
          actions: [
            if (_isEditing)
              IconButton(
                tooltip: 'Excluir treino',
                icon: const Icon(Icons.delete_outline),
                onPressed: _delete,
              ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: ListenableBuilder(
            listenable: widget.exercises,
            builder: (context, _) {
              final exercises = _resolvedExercises;
              return ReorderableListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                buildDefaultDragHandles: false,
                header: _Header(
                  titleController: _titleController,
                  autofocus: !_isEditing,
                  exerciseCount: exercises.length,
                ),
                footer: _Footer(
                  hasExercises: exercises.isNotEmpty,
                  showMissing: _showMissingExercises,
                  onPick: _pickExercises,
                ),
                itemCount: exercises.length,
                onReorderItem: _reorder,
                itemBuilder: (context, i) => _WorkoutExerciseTile(
                  key: ValueKey(exercises[i].id),
                  index: i,
                  exercise: exercises[i],
                  onRemove: () => _removeExercise(exercises[i].id),
                ),
              );
            },
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check),
              label: Text(_isEditing ? 'Salvar alterações' : 'Criar treino'),
            ),
          ),
        ),
      ),
    );
  }
}

/// Confirmação de exclusão, usada no formulário e na lista de treinos.
Future<bool> confirmDeleteWorkout(BuildContext context, Workout workout) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Excluir treino?'),
      content: Text(
        '"${workout.title}" será removido. '
        'Os exercícios continuam na sua biblioteca.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Excluir'),
        ),
      ],
    ),
  );
  return confirmed == true;
}

class _Header extends StatelessWidget {
  const _Header({
    required this.titleController,
    required this.autofocus,
    required this.exerciseCount,
  });

  final TextEditingController titleController;
  final bool autofocus;
  final int exerciseCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: titleController,
          autofocus: autofocus,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Título',
            hintText: 'Ex.: Treino A — Peito e tríceps',
            border: OutlineInputBorder(),
          ),
          validator: (value) => (value == null || value.trim().isEmpty)
              ? 'Informe o título do treino.'
              : null,
        ),
        const SizedBox(height: 24),
        Text(switch (exerciseCount) {
          0 => 'Exercícios',
          1 => 'Exercícios (1)',
          _ => 'Exercícios ($exerciseCount)',
        }, style: theme.textTheme.titleMedium),
        if (exerciseCount > 1)
          Text(
            'Arraste pela alça para mudar a ordem.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.hasExercises,
    required this.showMissing,
    required this.onPick,
  });

  final bool hasExercises;
  final bool showMissing;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!hasExercises)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              showMissing
                  ? 'Adicione pelo menos um exercício.'
                  : 'Nenhum exercício no treino ainda.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: showMissing
                    ? theme.colorScheme.error
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: onPick,
          icon: const Icon(Icons.playlist_add),
          label: Text(
            hasExercises
                ? 'Adicionar ou remover exercícios'
                : 'Adicionar exercícios',
          ),
        ),
      ],
    );
  }
}

class _WorkoutExerciseTile extends StatelessWidget {
  const _WorkoutExerciseTile({
    super.key,
    required this.index,
    required this.exercise,
    required this.onRemove,
  });

  final int index;
  final Exercise exercise;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
          leading: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ReorderableDragStartListener(
                index: index,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(
                    Icons.drag_indicator,
                    semanticLabel: 'Arrastar ${exercise.name}',
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              ExerciseThumbnail(exercise: exercise, size: 48),
            ],
          ),
          title: Text(
            '${index + 1}. ${exercise.name}',
            style: theme.textTheme.titleMedium,
          ),
          subtitle: Text(
            exercise.activation,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: IconButton(
            tooltip: 'Remover ${exercise.name}',
            icon: const Icon(Icons.remove_circle_outline),
            onPressed: onRemove,
          ),
        ),
      ),
    );
  }
}
