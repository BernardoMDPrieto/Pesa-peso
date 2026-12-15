import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/exercises_repository.dart';
import '../../data/sessions_repository.dart';
import '../../domain/exercise.dart';
import '../../domain/muscle_group.dart';
import '../../domain/workout.dart';
import '../../domain/workout_session.dart';
import '../exercises/widgets/exercise_progress_sheet.dart';
import '../exercises/widgets/exercise_thumbnail.dart';
import '../widgets/muscle_map.dart';

/// 4.5 Execução de treino: cronômetro desde o início e, para cada
/// exercício, uma lista vertical de séries (quantas o usuário quiser) com
/// carga e repetições. Tudo pode ser alterado até finalizar.
///
/// Ao finalizar, salva a sessão com as séries marcadas como feitas e
/// devolve a [WorkoutSession] pelo `Navigator.pop`.
class WorkoutSessionScreen extends StatefulWidget {
  const WorkoutSessionScreen({
    super.key,
    required this.workout,
    required this.exercises,
    required this.sessions,
    this.clock = DateTime.now,
  });

  final Workout workout;
  final ExercisesRepository exercises;
  final SessionsRepository sessions;

  /// Relógio usado pelo cronômetro (substituível nos testes).
  final DateTime Function() clock;

  @override
  State<WorkoutSessionScreen> createState() => _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends State<WorkoutSessionScreen> {
  late final DateTime _startedAt = widget.clock();
  late final List<Exercise> _exercises = [
    for (final id in widget.workout.exerciseIds) ?widget.exercises.byId(id),
  ];
  final Map<String, List<_SetDraft>> _sets = {};
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    for (final exercise in _exercises) {
      // Q12 provisório: sugere as séries da última vez (ainda não feitas).
      final last = widget.sessions.lastSetsOf(exercise.id);
      _sets[exercise.id] = last.isEmpty
          ? [_SetDraft()]
          : [for (final s in last) _SetDraft(load: s.load, reps: s.reps)];
    }
  }

  @override
  void dispose() {
    for (final drafts in _sets.values) {
      for (final draft in drafts) {
        draft.dispose();
      }
    }
    super.dispose();
  }

  void _addSet(Exercise exercise) {
    final drafts = _sets[exercise.id]!;
    // A nova série repete os valores da anterior, para agilizar.
    final previous = drafts.isEmpty ? null : drafts.last;
    setState(
      () => drafts.add(
        _SetDraft(
          load: parseLoad(previous?.loadController.text ?? ''),
          reps: parseReps(previous?.repsController.text ?? ''),
        ),
      ),
    );
  }

  void _removeSet(Exercise exercise, _SetDraft draft) {
    setState(() => _sets[exercise.id]!.remove(draft));
    // Libera os controladores depois que a linha sair da tela.
    WidgetsBinding.instance.addPostFrameCallback((_) => draft.dispose());
  }

  void _toggleDone(_SetDraft draft) {
    setState(() {
      if (draft.done) {
        draft.done = false;
        draft.showErrors = false;
      } else {
        draft.showErrors = true;
        draft.done = draft.isValid;
      }
    });
  }

  int get _doneCount =>
      _sets.values.expand((d) => d).where((d) => d.done).length;

  /// Músculos treinados até agora: para cada série concluída, os músculos
  /// do exercício contam uma série. Começa vazio e acompanha as marcações.
  Map<MuscleGroup, int> get _trainedMuscles {
    final trained = <MuscleGroup, int>{};
    for (final exercise in _exercises) {
      final done = _sets[exercise.id]!.where((d) => d.done).length;
      if (done == 0) continue;
      for (final muscle in exercise.muscles) {
        trained.update(muscle, (n) => n + done, ifAbsent: () => done);
      }
    }
    return trained;
  }

  Future<void> _finish() async {
    // Séries feitas podem ter sido editadas depois de marcadas.
    final invalid = [
      for (final d in _sets.values.expand((d) => d))
        if (d.done && !d.isValid) d,
    ];
    if (invalid.isNotEmpty) {
      setState(() {
        for (final d in invalid) {
          d.showErrors = true;
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Corrija as séries marcadas em vermelho.'),
        ),
      );
      return;
    }

    final done = _doneCount;
    if (done == 0) {
      await _confirmLeave(
        title: 'Nenhuma série feita',
        message:
            'Marque as séries feitas (✓) para salvá-las. '
            'Sem nenhuma série, o treino não é salvo.',
      );
      return;
    }

    final finishedAt = widget.clock();
    final pending = _sets.values.expand((d) => d).length - done;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Finalizar treino?'),
        content: Text(
          [
            '${_plural(done, 'série feita', 'séries feitas')} em '
                '${formatElapsed(finishedAt.difference(_startedAt))}.',
            if (pending > 0)
              '${_plural(pending, 'série não marcada será descartada', 'séries não marcadas serão descartadas')}.',
          ].join('\n\n'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Continuar treino'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Finalizar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final session = widget.sessions.save(
      workoutId: widget.workout.id,
      workoutTitle: widget.workout.title,
      startedAt: _startedAt,
      finishedAt: finishedAt,
      sets: [
        for (final exercise in _exercises)
          for (final d in _sets[exercise.id]!)
            if (d.done)
              SessionSet(
                exerciseId: exercise.id,
                load: parseLoad(d.loadController.text)!,
                reps: parseReps(d.repsController.text)!,
              ),
      ],
    );
    _finished = true;
    Navigator.of(context).pop(session);
  }

  /// Pergunta se o usuário quer sair descartando o treino.
  Future<void> _confirmLeave({
    required String title,
    required String message,
  }) async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Continuar treino'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Descartar treino'),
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
    final theme = Theme.of(context);
    return PopScope<Object?>(
      canPop: _finished,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _confirmLeave(
          title: 'Sair do treino?',
          message:
              'O treino em andamento será descartado. '
              'Para salvar, use "Finalizar treino".',
        );
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.workout.title),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(56),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _ElapsedTime(startedAt: _startedAt, clock: widget.clock),
            ),
          ),
        ),
        body: _exercises.isEmpty
            ? Center(
                child: Text(
                  'Este treino não tem exercícios.',
                  style: theme.textTheme.bodyLarge,
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
                // Primeiro item: músculos treinados; depois, os exercícios.
                itemCount: _exercises.length + 1,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  if (i == 0) {
                    return _TrainedMusclesCard(trained: _trainedMuscles);
                  }
                  final exercise = _exercises[i - 1];
                  return _ExerciseCard(
                    exercise: exercise,
                    sets: _sets[exercise.id]!,
                    onAddSet: () => _addSet(exercise),
                    onRemoveSet: (d) => _removeSet(exercise, d),
                    onToggleDone: _toggleDone,
                    onEdited: () => setState(() {}),
                    onShowProgress: () => showExerciseProgressSheet(
                      context,
                      exercise: exercise,
                      sessions: widget.sessions,
                      clock: widget.clock,
                      note:
                          'Mostra os treinos já finalizados. As séries de '
                          'hoje entram aqui quando você finalizar o treino.',
                    ),
                  );
                },
              ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: FilledButton.icon(
              onPressed: _finish,
              icon: const Icon(Icons.flag),
              label: Text(
                _doneCount == 0
                    ? 'Finalizar treino'
                    : 'Finalizar treino (${_plural(_doneCount, 'série', 'séries')})',
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _plural(int n, String one, String many) =>
    n == 1 ? '1 $one' : '$n $many';

/// Carga digitada (aceita vírgula ou ponto). Vazio vale 0 (peso do corpo).
/// `null` se inválida.
double? parseLoad(String text) {
  final trimmed = text.trim().replaceAll(',', '.');
  if (trimmed.isEmpty) return 0;
  final value = double.tryParse(trimmed);
  if (value == null || value < 0 || value > 1000) return null;
  return value;
}

/// Repetições digitadas: inteiro de 1 a 999; `null` se inválidas.
int? parseReps(String text) {
  final value = int.tryParse(text.trim());
  if (value == null || value < 1 || value > 999) return null;
  return value;
}

/// Carga para exibir: `20`, `2,5`, `1,25`.
String formatLoad(double load) {
  if (load == load.roundToDouble()) return load.toInt().toString();
  var text = load.toStringAsFixed(2);
  if (text.endsWith('0')) text = text.substring(0, text.length - 1);
  return text.replaceAll('.', ',');
}

/// Duração no formato do cronômetro: `05:09` ou `1:02:03`.
String formatElapsed(Duration elapsed) {
  final d = elapsed.isNegative ? Duration.zero : elapsed;
  String two(int n) => n.toString().padLeft(2, '0');
  final minutes = two(d.inMinutes.remainder(60));
  final seconds = two(d.inSeconds.remainder(60));
  return d.inHours > 0 ? '${d.inHours}:$minutes:$seconds' : '$minutes:$seconds';
}

/// Série em edição: os campos de texto e se já foi feita.
class _SetDraft {
  _SetDraft({double? load, int? reps})
    : loadController = TextEditingController(
        text: load == null || load == 0 ? '' : formatLoad(load),
      ),
      repsController = TextEditingController(text: reps?.toString() ?? '');

  static int _sequence = 0;

  /// Chave estável da linha, mesmo quando outras séries são removidas.
  final int id = _sequence++;
  final TextEditingController loadController;
  final TextEditingController repsController;
  bool done = false;

  /// Mostra os erros só depois que o usuário tentou marcar a série.
  bool showErrors = false;

  bool get loadValid => parseLoad(loadController.text) != null;
  bool get repsValid => parseReps(repsController.text) != null;
  bool get isValid => loadValid && repsValid;

  void dispose() {
    loadController.dispose();
    repsController.dispose();
  }
}

/// Cronômetro: atualiza só este texto a cada segundo.
class _ElapsedTime extends StatefulWidget {
  const _ElapsedTime({required this.startedAt, required this.clock});

  final DateTime startedAt;
  final DateTime Function() clock;

  @override
  State<_ElapsedTime> createState() => _ElapsedTimeState();
}

class _ElapsedTimeState extends State<_ElapsedTime> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    // Calcula pela hora de início: não atrasa mesmo se um tique se perder.
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.timer_outlined, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          formatElapsed(widget.clock().difference(widget.startedAt)),
          semanticsLabel: 'Tempo de treino',
          style: theme.textTheme.headlineMedium?.copyWith(
            color: theme.colorScheme.primary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.exercise,
    required this.sets,
    required this.onAddSet,
    required this.onRemoveSet,
    required this.onToggleDone,
    required this.onEdited,
    required this.onShowProgress,
  });

  final Exercise exercise;
  final List<_SetDraft> sets;
  final VoidCallback onAddSet;
  final ValueChanged<_SetDraft> onRemoveSet;
  final ValueChanged<_SetDraft> onToggleDone;
  final VoidCallback onEdited;
  final VoidCallback onShowProgress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final done = sets.where((s) => s.done).length;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ExerciseThumbnail(exercise: exercise, size: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(exercise.name, style: theme.textTheme.titleMedium),
                      Text(
                        '$done de ${_plural(sets.length, 'série feita', 'séries feitas')}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                // Atalho: evolução deste exercício sem sair do treino.
                IconButton(
                  tooltip: 'Ver evolução de ${exercise.name}',
                  icon: const Icon(Icons.show_chart),
                  onPressed: onShowProgress,
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final (i, draft) in sets.indexed)
              _SetRow(
                key: ValueKey(draft.id),
                exerciseId: exercise.id,
                index: i,
                draft: draft,
                onToggleDone: () => onToggleDone(draft),
                onRemove: () => onRemoveSet(draft),
                onEdited: onEdited,
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: onAddSet,
                icon: const Icon(Icons.add),
                label: const Text('Adicionar série'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetRow extends StatelessWidget {
  const _SetRow({
    super.key,
    required this.exerciseId,
    required this.index,
    required this.draft,
    required this.onToggleDone,
    required this.onRemove,
    required this.onEdited,
  });

  final String exerciseId;
  final int index;
  final _SetDraft draft;
  final VoidCallback onToggleDone;
  final VoidCallback onRemove;
  final VoidCallback onEdited;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final number = index + 1;
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.fromLTRB(8, 6, 0, 6),
      decoration: BoxDecoration(
        color: draft.done
            ? colors.primaryContainer.withValues(alpha: 0.45)
            : null,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 28,
            height: 48,
            child: Center(
              child: Text(
                '$number',
                semanticsLabel: 'Série $number',
                style: theme.textTheme.titleMedium,
              ),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: TextField(
              key: Key('load-$exerciseId-$index'),
              controller: draft.loadController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                LengthLimitingTextInputFormatter(6),
              ],
              textInputAction: TextInputAction.next,
              onChanged: (_) => onEdited(),
              decoration: InputDecoration(
                labelText: 'Carga',
                suffixText: 'kg',
                hintText: '0',
                isDense: true,
                border: const OutlineInputBorder(),
                errorText: draft.showErrors && !draft.loadValid
                    ? 'Inválida'
                    : null,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              key: Key('reps-$exerciseId-$index'),
              controller: draft.repsController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(3),
              ],
              onChanged: (_) => onEdited(),
              decoration: InputDecoration(
                labelText: 'Reps',
                isDense: true,
                border: const OutlineInputBorder(),
                errorText: draft.showErrors && !draft.repsValid
                    ? 'Informe'
                    : null,
              ),
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            key: Key('done-$exerciseId-$index'),
            tooltip: draft.done
                ? 'Desmarcar série $number'
                : 'Marcar série $number como feita',
            isSelected: draft.done,
            icon: const Icon(Icons.check_circle_outline),
            selectedIcon: Icon(Icons.check_circle, color: colors.primary),
            onPressed: onToggleDone,
          ),
          IconButton(
            key: Key('remove-$exerciseId-$index'),
            tooltip: 'Remover série $number',
            icon: Icon(Icons.close, color: colors.onSurfaceVariant),
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}

/// Músculos treinados na sessão: mapa do corpo preenchido conforme as
/// séries são concluídas, com quantas séries cada músculo recebeu.
class _TrainedMusclesCard extends StatelessWidget {
  const _TrainedMusclesCard({required this.trained});

  final Map<MuscleGroup, int> trained;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.accessibility_new, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Músculos treinados',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            MuscleMap(selected: trained.keys.toSet(), maxWidth: 300),
            const SizedBox(height: 8),
            if (trained.isEmpty)
              Text(
                'Conclua uma série (✓) para marcar os músculos do exercício.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              )
            else
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final muscle in MuscleGroup.sorted(trained.keys))
                    Chip(
                      visualDensity: VisualDensity.compact,
                      label: Text(
                        '${muscle.label} · ${_plural(trained[muscle]!, 'série', 'séries')}',
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
