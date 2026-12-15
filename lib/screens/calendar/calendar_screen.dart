import 'package:material_ui/material_ui.dart';

import '../../data/exercises_repository.dart';
import '../../data/sessions_repository.dart';
import '../../domain/workout_session.dart';
import 'date_labels.dart';
import 'session_detail_screen.dart';

/// 4.6 Calendário (semanas): os sete dias da semana, quais foram treinados
/// e qual treino foi feito em cada um. Preenchido automaticamente pelas
/// sessões finalizadas (Q24 provisório).
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({
    super.key,
    required this.sessions,
    required this.exercises,
    this.clock = DateTime.now,
  });

  final SessionsRepository sessions;
  final ExercisesRepository exercises;

  /// Relógio para saber qual é "hoje" (substituível nos testes).
  final DateTime Function() clock;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _weekStart = weekStart(widget.clock());

  DateTime get _today => dateOnly(widget.clock());
  bool get _isCurrentWeek => isSameDay(_weekStart, weekStart(_today));

  void _moveWeeks(int weeks) =>
      setState(() => _weekStart = addDays(_weekStart, 7 * weeks));

  void _goToToday() => setState(() => _weekStart = weekStart(_today));

  void _openSession(WorkoutSession session) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            SessionDetailScreen(session: session, exercises: widget.exercises),
      ),
    );
  }

  /// Sessões da semana mostrada, agrupadas por dia (0 = segunda).
  List<List<WorkoutSession>> _sessionsByDay() {
    final days = List.generate(7, (_) => <WorkoutSession>[]);
    final end = addDays(_weekStart, 7);
    for (final session in widget.sessions.all) {
      final start = session.startedAt;
      if (start.isBefore(_weekStart) || !start.isBefore(end)) continue;
      days[start.weekday - DateTime.monday].add(session);
    }
    for (final day in days) {
      day.sort((a, b) => a.startedAt.compareTo(b.startedAt));
    }
    return days;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendário'),
        actions: [
          if (!_isCurrentWeek)
            TextButton.icon(
              onPressed: _goToToday,
              icon: const Icon(Icons.today),
              label: const Text('Hoje'),
            ),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.sessions,
        builder: (context, _) {
          final today = _today;
          final byDay = _sessionsByDay();
          final trainedDays = byDay.where((d) => d.isNotEmpty).length;
          return Column(
            children: [
              _WeekHeader(
                weekStart: _weekStart,
                currentWeekStart: weekStart(today),
                trainedDays: trainedDays,
                onPrevious: () => _moveWeeks(-1),
                // Semanas futuras ainda não têm treino feito.
                onNext: _isCurrentWeek ? null : () => _moveWeeks(1),
              ),
              _WeekStrip(weekStart: _weekStart, today: today, byDay: byDay),
              const Divider(height: 1),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: [
                    if (trainedDays == 0)
                      const _EmptyWeek()
                    else
                      for (var i = 0; i < 7; i++)
                        _DaySection(
                          day: addDays(_weekStart, i),
                          isToday: isSameDay(addDays(_weekStart, i), today),
                          isFuture: addDays(_weekStart, i).isAfter(today),
                          sessions: byDay[i],
                          onOpen: _openSession,
                        ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

String _plural(int n, String one, String many) =>
    n == 1 ? '1 $one' : '$n $many';

class _WeekHeader extends StatelessWidget {
  const _WeekHeader({
    required this.weekStart,
    required this.currentWeekStart,
    required this.trainedDays,
    required this.onPrevious,
    required this.onNext,
  });

  final DateTime weekStart;
  final DateTime currentWeekStart;
  bool get isCurrentWeek => isSameDay(weekStart, currentWeekStart);
  final int trainedDays;
  final VoidCallback onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = isCurrentWeek
        ? 'Esta semana'
        : isSameDay(addDays(weekStart, 7), currentWeekStart)
        ? 'Semana passada'
        : null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Semana anterior',
            icon: const Icon(Icons.chevron_left),
            onPressed: onPrevious,
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  title ?? weekRange(weekStart),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium,
                ),
                Text(
                  [
                    if (title != null) weekRange(weekStart),
                    trainedDays == 0
                        ? 'nenhum dia treinado'
                        : _plural(
                            trainedDays,
                            'dia treinado',
                            'dias treinados',
                          ),
                  ].join(' · '),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Próxima semana',
            icon: const Icon(Icons.chevron_right),
            onPressed: onNext,
          ),
        ],
      ),
    );
  }
}

/// Os sete dias lado a lado; os treinados ficam preenchidos.
class _WeekStrip extends StatelessWidget {
  const _WeekStrip({
    required this.weekStart,
    required this.today,
    required this.byDay,
  });

  final DateTime weekStart;
  final DateTime today;
  final List<List<WorkoutSession>> byDay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
      child: Row(
        children: [
          for (var i = 0; i < 7; i++)
            Expanded(
              child: Builder(
                builder: (context) {
                  final day = addDays(weekStart, i);
                  final trained = byDay[i].isNotEmpty;
                  final isToday = isSameDay(day, today);
                  final isFuture = day.isAfter(today);
                  return Semantics(
                    label:
                        '${weekdayLong(day)}, ${dayMonth(day)}'
                        '${isToday ? ', hoje' : ''}: '
                        '${trained ? 'treinou' : 'sem treino'}',
                    excludeSemantics: true,
                    child: Column(
                      children: [
                        Text(
                          weekdayShort(day),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: isToday
                                ? colors.primary
                                : colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: 38,
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: trained ? colors.primary : null,
                            border: isToday && !trained
                                ? Border.all(color: colors.primary, width: 2)
                                : null,
                          ),
                          child: Text(
                            '${day.day}',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: trained
                                  ? colors.onPrimary
                                  : isFuture
                                  ? colors.outline
                                  : colors.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        // Mais de um treino no dia: um ponto por treino extra.
                        SizedBox(
                          height: 6,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (var k = 1; k < byDay[i].length && k < 4; k++)
                                Container(
                                  width: 4,
                                  height: 4,
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: colors.primary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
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

/// Um dia da semana: nome, data e os treinos feitos (ou "Sem treino").
class _DaySection extends StatelessWidget {
  const _DaySection({
    required this.day,
    required this.isToday,
    required this.isFuture,
    required this.sessions,
    required this.onOpen,
  });

  final DateTime day;
  final bool isToday;
  final bool isFuture;
  final List<WorkoutSession> sessions;
  final ValueChanged<WorkoutSession> onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${weekdayLong(day)}, ${dayMonth(day)}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: sessions.isEmpty ? muted : null,
                  ),
                ),
              ),
              if (isToday)
                Text(
                  'Hoje',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          if (sessions.isEmpty)
            Text(
              isFuture ? '—' : 'Sem treino',
              style: theme.textTheme.bodyMedium?.copyWith(color: muted),
            )
          else
            for (final session in sessions)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Card(
                  margin: EdgeInsets.zero,
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    leading: Icon(
                      Icons.check_circle,
                      color: theme.colorScheme.primary,
                    ),
                    title: Text(
                      session.workoutTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                    subtitle: Text(
                      '${timeOfDay(session.startedAt)} · '
                      '${shortDuration(session.duration)} · '
                      '${_plural(session.sets.length, 'série', 'séries')}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => onOpen(session),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class _EmptyWeek extends StatelessWidget {
  const _EmptyWeek();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 16),
      child: Column(
        children: [
          Icon(
            Icons.event_available,
            size: 56,
            color: theme.colorScheme.outline,
          ),
          const SizedBox(height: 16),
          Text(
            'Nenhum treino nesta semana',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Os treinos finalizados aparecem aqui, no dia em que foram feitos.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
