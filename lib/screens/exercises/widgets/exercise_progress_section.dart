import 'package:material_ui/material_ui.dart';

import '../../../data/sessions_repository.dart';
import '../../../domain/exercise_progress.dart';
import '../../calendar/date_labels.dart';
import '../../session/workout_session_screen.dart' show formatLoad;
import 'progress_chart.dart';

/// Período do gráfico (Q22 provisório).
enum ProgressPeriod {
  month('1M', 30),
  quarter('3M', 91),
  half('6M', 182),
  year('1A', 365),
  all('Tudo', null);

  const ProgressPeriod(this.label, this.days);

  final String label;
  final int? days;
}

/// 4.4 Evolução do exercício: destaques, gráfico por data e histórico de
/// cada treino em que ele foi feito (a lista é a "tabela" do gráfico: todo
/// valor do gráfico também está nela).
class ExerciseProgressSection extends StatefulWidget {
  const ExerciseProgressSection({
    super.key,
    required this.exerciseId,
    required this.sessions,
    this.clock = DateTime.now,
  });

  final String exerciseId;
  final SessionsRepository sessions;
  final DateTime Function() clock;

  @override
  State<ExerciseProgressSection> createState() =>
      _ExerciseProgressSectionState();
}

class _ExerciseProgressSectionState extends State<ExerciseProgressSection> {
  ProgressMetric? _metric;
  ProgressPeriod _period = ProgressPeriod.all;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.sessions,
      builder: (context, _) {
        final history = exerciseHistory(widget.exerciseId, widget.sessions.all);
        if (history.isEmpty) return const _NoHistory();
        final metric = _metric ??= defaultMetricFor(history);
        final days = _period.days;
        final from = days == null
            ? null
            : dateOnly(widget.clock()).subtract(Duration(days: days));
        final shown = [
          for (final e in history)
            if (from == null || !e.date.isBefore(from)) e,
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Highlights(history: history),
            const SizedBox(height: 16),
            // Filtro de período: vale para o gráfico e o histórico abaixo.
            SegmentedButton<ProgressPeriod>(
              showSelectedIcon: false,
              segments: [
                for (final p in ProgressPeriod.values)
                  ButtonSegment(value: p, label: Text(p.label)),
              ],
              selected: {_period},
              onSelectionChanged: (s) => setState(() => _period = s.single),
            ),
            const SizedBox(height: 12),
            SegmentedButton<ProgressMetric>(
              showSelectedIcon: false,
              segments: [
                for (final m in ProgressMetric.values)
                  ButtonSegment(value: m, label: Text(m.shortLabel)),
              ],
              selected: {metric},
              onSelectionChanged: (s) => setState(() => _metric = s.single),
            ),
            const SizedBox(height: 16),
            if (shown.isEmpty)
              const _EmptyPeriod()
            else
              _ChartBlock(entries: shown, metric: metric),
            const SizedBox(height: 16),
            _HistoryList(entries: shown, metric: metric),
          ],
        );
      },
    );
  }
}

/// Valor com unidade: "22,5 kg", "1.250 kg", "12 reps".
String formatMetricValue(ProgressMetric metric, double value) =>
    '${_number(metric, value)} ${metric.unit}';

String _number(ProgressMetric metric, double value) => switch (metric) {
  ProgressMetric.maxLoad => formatLoad(value),
  ProgressMetric.oneRepMax => formatLoad((value * 10).round() / 10),
  ProgressMetric.volume => _thousands(value.round()),
  ProgressMetric.maxReps => value.round().toString(),
};

/// Marca do eixo Y: número curto, sem unidade ("20", "2,5", "12 mil").
String _tick(double value) {
  if (value >= 10000) return '${_thousands((value / 1000).round())} mil';
  return value == value.roundToDouble()
      ? _thousands(value.round())
      : formatLoad(value);
}

/// 12500 → "12.500".
String _thousands(int n) {
  final digits = n.abs().toString();
  final buffer = StringBuffer(n < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

/// "20 kg × 10" ou "Peso do corpo × 12".
String formatSet(double load, int reps) =>
    load == 0 ? 'Peso do corpo × $reps' : '${formatLoad(load)} kg × $reps';

class _Highlights extends StatelessWidget {
  const _Highlights({required this.history});

  final List<ExerciseHistoryEntry> history;

  @override
  Widget build(BuildContext context) {
    final withLoad = history.any((e) => e.sets.any((s) => s.load > 0));
    // Recorde: a série mais pesada de todas (ou a com mais repetições).
    final best = history.map((e) => (entry: e, set: e.heaviestSet)).reduce((
      a,
      b,
    ) {
      final x = a.set, y = b.set;
      final better = withLoad
          ? y.load > x.load || (y.load == x.load && y.reps > x.reps)
          : y.reps > x.reps;
      return better ? b : a;
    });
    final count = history.length;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _StatTile(
            label: withLoad ? 'Recorde de carga' : 'Recorde de repetições',
            value: withLoad
                ? '${formatLoad(best.set.load)} kg'
                : '${best.set.reps} reps',
            detail: withLoad
                ? '× ${best.set.reps} · ${axisDate(best.entry.date)}'
                : axisDate(best.entry.date),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatTile(
            label: 'Último treino',
            value: axisDate(history.last.date),
            detail: formatSet(
              history.last.heaviestSet.load,
              history.last.heaviestSet.reps,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatTile(
            label: 'Feito em',
            value: '$count',
            detail: count == 1 ? 'treino' : 'treinos',
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.detail,
  });

  final String label;
  final String value;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              maxLines: 2,
              style: theme.textTheme.labelSmall?.copyWith(color: muted),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              detail,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChartBlock extends StatelessWidget {
  const _ChartBlock({required this.entries, required this.metric});

  final List<ExerciseHistoryEntry> entries;
  final ProgressMetric metric;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final points = [
      for (final e in entries) ChartPoint(e.date, e.valueOf(metric)),
    ];
    final first = points.first, last = points.last;
    final change = last.value - first.value;
    final values = points.map((p) => p.value);
    final low = values.reduce((a, b) => a < b ? a : b);
    final high = values.reduce((a, b) => a > b ? a : b);
    String fmt(double v) => formatMetricValue(metric, v);

    final changeText = points.length < 2
        ? 'Só 1 treino no período'
        : change == 0
        ? 'Sem variação no período'
        : '${change > 0 ? '+' : '−'}${fmt(change.abs())} desde '
              '${dayMonth(first.date)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('${metric.label} por treino', style: theme.textTheme.titleSmall),
        Text(
          changeText,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        ProgressChart(
          // Chave por métrica e período: o cursor some ao trocar.
          key: ValueKey('$metric-${points.length}-${first.date}'),
          points: points,
          formatValue: fmt,
          formatTick: _tick,
          formatDate: fullDate,
          formatAxisDate: axisDate,
          semanticsLabel:
              'Gráfico de ${metric.label.toLowerCase()}: '
              '${points.length} treinos, de ${fullDate(first.date)} a '
              '${fullDate(last.date)}; mínimo ${fmt(low)}, máximo '
              '${fmt(high)}, último ${fmt(last.value)}.',
        ),
      ],
    );
  }
}

/// Histórico (mais recente primeiro): data, treino, séries e o valor da
/// métrica — os mesmos números do gráfico, sem precisar tocar nele.
class _HistoryList extends StatelessWidget {
  const _HistoryList({required this.entries, required this.metric});

  final List<ExerciseHistoryEntry> entries;
  final ProgressMetric metric;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Histórico', style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        for (final e in entries.reversed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${dayMonth(e.date)} · ${e.session.workoutTitle}',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        e.sets
                            .map((s) => formatSet(s.load, s.reps))
                            .join('  ·  '),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  formatMetricValue(metric, e.valueOf(metric)),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _NoHistory extends StatelessWidget {
  const _NoHistory();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      'Faça este exercício num treino para ver a evolução da carga aqui.',
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _EmptyPeriod extends StatelessWidget {
  const _EmptyPeriod();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Text(
        'Nenhum treino com este exercício no período.',
        textAlign: TextAlign.center,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
