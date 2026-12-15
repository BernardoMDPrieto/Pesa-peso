import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Um ponto do gráfico: data da sessão e valor da métrica.
class ChartPoint {
  const ChartPoint(this.date, this.value);

  final DateTime date;
  final double value;
}

/// Gráfico de linha de uma série ao longo do tempo (evolução de carga).
///
/// Segue a especificação de gráficos do app: linha de 2 px, área a 10%,
/// marcadores de 8 px com anel na cor do fundo, grade fina e discreta,
/// rótulo só no último ponto e no maior valor, e um cursor (toque ou
/// arraste) com o valor e a data. Todos os valores também aparecem na
/// lista de histórico abaixo do gráfico.
class ProgressChart extends StatefulWidget {
  const ProgressChart({
    super.key,
    required this.points,
    required this.formatValue,
    required this.formatTick,
    required this.formatDate,
    required this.formatAxisDate,
    required this.semanticsLabel,
    this.plotHeight = 200,
  });

  /// Pontos em ordem de data.
  final List<ChartPoint> points;

  /// Valor com unidade (rótulos e cursor), ex.: "22,5 kg".
  final String Function(double value) formatValue;

  /// Valor curto para o eixo Y, ex.: "20".
  final String Function(double value) formatTick;

  /// Data completa (cursor), ex.: "14 de dez. de 2026".
  final String Function(DateTime date) formatDate;

  /// Data curta (eixo X), ex.: "14 dez".
  final String Function(DateTime date) formatAxisDate;

  /// Resumo do gráfico para leitores de tela.
  final String semanticsLabel;

  /// Altura da área do gráfico; a faixa das datas fica abaixo dela.
  final double plotHeight;

  @override
  State<ProgressChart> createState() => _ProgressChartState();
}

class _ProgressChartState extends State<ProgressChart> {
  int? _selected;

  @override
  void didUpdateWidget(ProgressChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.points != widget.points) _selected = null;
  }

  void _select(Offset position, _ChartLayout layout) {
    final index = layout.nearestIndex(position.dx);
    if (index != _selected) setState(() => _selected = index);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textStyle = theme.textTheme.labelSmall!.copyWith(
      color: colors.onSurfaceVariant,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final labelStyle = theme.textTheme.labelMedium!.copyWith(
      color: colors.onSurface,
      fontWeight: FontWeight.w600,
    );

    return Semantics(
      container: true,
      label: widget.semanticsLabel,
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(
            constraints.maxWidth,
            widget.plotHeight + _ChartLayout.axisBand,
          );
          final layout = _ChartLayout(
            size: size,
            points: widget.points,
            formatTick: widget.formatTick,
            tickStyle: textStyle,
          );
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) => _select(d.localPosition, layout),
            onHorizontalDragStart: (d) => _select(d.localPosition, layout),
            onHorizontalDragUpdate: (d) => _select(d.localPosition, layout),
            child: CustomPaint(
              size: size,
              painter: _ProgressChartPainter(
                layout: layout,
                selected: _selected,
                series: colors.primary,
                grid: colors.outlineVariant,
                surface: colors.surface,
                tooltipBackground: colors.inverseSurface,
                tooltipText: colors.onInverseSurface,
                tickStyle: textStyle,
                labelStyle: labelStyle,
                formatValue: widget.formatValue,
                formatDate: widget.formatDate,
                formatAxisDate: widget.formatAxisDate,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Escalas e posições do gráfico (compartilhadas por desenho e toque).
class _ChartLayout {
  _ChartLayout({
    required this.size,
    required this.points,
    required String Function(double) formatTick,
    required TextStyle tickStyle,
  }) {
    final values = points.map((p) => p.value);
    ticks = niceTicks(values.reduce(math.min), values.reduce(math.max));
    tickLabels = [for (final t in ticks) formatTick(t)];
    final widest = tickLabels
        .map((t) => _measure(t, tickStyle).width)
        .reduce(math.max);
    plot = Rect.fromLTRB(
      widest + 8,
      _topPadding,
      size.width - _sidePadding,
      size.height - axisBand,
    );
  }

  /// Faixa abaixo do gráfico para as datas.
  static const double axisBand = 24;

  /// Espaço acima para o rótulo do ponto mais alto.
  static const double _topPadding = 30;

  /// Margem para o marcador do último ponto não encostar na borda.
  static const double _sidePadding = 8;

  final Size size;
  final List<ChartPoint> points;
  late final List<double> ticks;
  late final List<String> tickLabels;
  late final Rect plot;

  double get _minY => ticks.first;
  double get _maxY => ticks.last;

  double y(double value) =>
      plot.bottom - (value - _minY) / (_maxY - _minY) * plot.height;

  double x(DateTime date) {
    final first = points.first.date.millisecondsSinceEpoch;
    final last = points.last.date.millisecondsSinceEpoch;
    // Margem interna para os marcadores das pontas.
    final inner = plot.deflate(8);
    if (last == first) return inner.center.dx;
    return inner.left +
        (date.millisecondsSinceEpoch - first) / (last - first) * inner.width;
  }

  Offset at(int i) => Offset(x(points[i].date), y(points[i].value));

  int nearestIndex(double dx) {
    var best = 0;
    for (var i = 1; i < points.length; i++) {
      if ((at(i).dx - dx).abs() < (at(best).dx - dx).abs()) best = i;
    }
    return best;
  }
}

/// Marcas do eixo Y em números "redondos" (1, 2, 2,5 ou 5 × 10ⁿ), cobrindo
/// de [low] a [high]. Nunca abaixo de zero quando os dados não são.
List<double> niceTicks(double low, double high, {int count = 4}) {
  var lo = math.min(low, high);
  var hi = math.max(low, high);
  if (hi == lo) {
    final pad = lo == 0 ? 1.0 : lo.abs() * 0.1;
    lo -= pad;
    hi += pad;
  }
  final raw = (hi - lo) / count;
  final magnitude = math
      .pow(10, (math.log(raw) / math.ln10).floor())
      .toDouble();
  final fraction = raw / magnitude;
  final step =
      magnitude *
      (fraction <= 1
          ? 1
          : fraction <= 2
          ? 2
          : fraction <= 2.5
          ? 2.5
          : fraction <= 5
          ? 5
          : 10);
  var start = (lo / step).floor() * step;
  if (low >= 0 && start < 0) start = 0;
  final end = (hi / step).ceil() * step;
  return [
    for (var v = start; v <= end + step / 2; v += step)
      // Evita 0,30000000000000004.
      double.parse(v.toStringAsFixed(6)),
  ];
}

TextPainter _measure(String text, TextStyle style) => TextPainter(
  text: TextSpan(text: text, style: style),
  textDirection: TextDirection.ltr,
)..layout();

class _ProgressChartPainter extends CustomPainter {
  _ProgressChartPainter({
    required this.layout,
    required this.selected,
    required this.series,
    required this.grid,
    required this.surface,
    required this.tooltipBackground,
    required this.tooltipText,
    required this.tickStyle,
    required this.labelStyle,
    required this.formatValue,
    required this.formatDate,
    required this.formatAxisDate,
  });

  final _ChartLayout layout;
  final int? selected;
  final Color series;
  final Color grid;
  final Color surface;
  final Color tooltipBackground;
  final Color tooltipText;
  final TextStyle tickStyle;
  final TextStyle labelStyle;
  final String Function(double) formatValue;
  final String Function(DateTime) formatDate;
  final String Function(DateTime) formatAxisDate;

  List<ChartPoint> get points => layout.points;
  Rect get plot => layout.plot;

  @override
  void paint(Canvas canvas, Size size) {
    _paintGridAndTicks(canvas);
    _paintDates(canvas);
    _paintSeries(canvas);
    _paintDirectLabels(canvas);
    if (selected != null) _paintCursor(canvas, selected!);
  }

  void _paintGridAndTicks(Canvas canvas) {
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final (i, tick) in layout.ticks.indexed) {
      final y = layout.y(tick).roundToDouble() + 0.5;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), gridPaint);
      final label = _measure(layout.tickLabels[i], tickStyle);
      label.paint(
        canvas,
        Offset(plot.left - 8 - label.width, y - label.height / 2),
      );
    }
  }

  /// Datas no eixo X: primeira, última e uma do meio, sem sobrepor.
  void _paintDates(Canvas canvas) {
    // Prioridade: primeira, última e, se couber, a do meio.
    final order = <int>{0, points.length - 1, points.length ~/ 2};
    final drawn = <Rect>[];
    for (final i in order) {
      final label = _measure(formatAxisDate(points[i].date), tickStyle);
      final left = (layout.x(points[i].date) - label.width / 2).clamp(
        0.0,
        math.max(0.0, layout.size.width - label.width),
      ).toDouble();
      final rect = Rect.fromLTWH(
        left,
        plot.bottom + 6,
        label.width,
        label.height,
      );
      if (drawn.any((r) => r.inflate(6).overlaps(rect))) continue;
      label.paint(canvas, rect.topLeft);
      drawn.add(rect);
    }
  }

  void _paintSeries(Canvas canvas) {
    final offsets = [for (var i = 0; i < points.length; i++) layout.at(i)];
    if (offsets.length > 1) {
      final line = Path()..moveTo(offsets.first.dx, offsets.first.dy);
      for (final o in offsets.skip(1)) {
        line.lineTo(o.dx, o.dy);
      }
      final area = Path.from(line)
        ..lineTo(offsets.last.dx, plot.bottom)
        ..lineTo(offsets.first.dx, plot.bottom)
        ..close();
      canvas.drawPath(area, Paint()..color = series.withValues(alpha: 0.1));
      canvas.drawPath(
        line,
        Paint()
          ..color = series
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    }
    // Com muitos pontos, marcadores só onde importam.
    final dense = offsets.length > 40;
    for (final (i, o) in offsets.indexed) {
      final important = i == offsets.length - 1 || i == _maxIndex;
      if (dense && !important && i != selected) continue;
      _paintMarker(canvas, o, radius: i == selected ? 6 : 4);
    }
  }

  void _paintMarker(Canvas canvas, Offset center, {double radius = 4}) {
    // Anel de 2 px na cor do fundo, depois o ponto.
    canvas.drawCircle(center, radius + 2, Paint()..color = surface);
    canvas.drawCircle(center, radius, Paint()..color = series);
  }

  int get _maxIndex {
    var best = 0;
    for (var i = 1; i < points.length; i++) {
      if (points[i].value > points[best].value) best = i;
    }
    return best;
  }

  /// Rótulos diretos: o último valor e o maior (se for outro ponto).
  void _paintDirectLabels(Canvas canvas) {
    final last = points.length - 1;
    final drawn = <Rect>[];
    for (final i in {last, _maxIndex}) {
      if (i == selected) continue;
      final label = _measure(formatValue(points[i].value), labelStyle);
      final o = layout.at(i);
      final left = (o.dx - label.width / 2).clamp(
        0.0,
        layout.size.width - label.width,
      );
      var top = o.dy - 10 - label.height;
      if (top < 0) top = o.dy + 10;
      final rect = Rect.fromLTWH(left, top, label.width, label.height);
      if (drawn.any((r) => r.inflate(4).overlaps(rect))) continue;
      label.paint(canvas, rect.topLeft);
      drawn.add(rect);
    }
  }

  /// Cursor: linha vertical no ponto escolhido e balão com valor e data.
  void _paintCursor(Canvas canvas, int i) {
    final o = layout.at(i);
    canvas.drawLine(
      Offset(o.dx, plot.top),
      Offset(o.dx, plot.bottom),
      Paint()
        ..color = tickStyle.color!
        ..strokeWidth = 1,
    );
    _paintMarker(canvas, o, radius: 6);

    final value = _measure(
      formatValue(points[i].value),
      labelStyle.copyWith(color: tooltipText),
    );
    final date = _measure(
      formatDate(points[i].date),
      tickStyle.copyWith(color: tooltipText.withValues(alpha: 0.8)),
    );
    const pad = 8.0;
    final width = math.max(value.width, date.width) + pad * 2;
    final height = value.height + date.height + pad * 2 + 2;
    // Ao lado do ponto, do lado que tiver espaço.
    var left = o.dx + 12;
    if (left + width > layout.size.width) left = o.dx - 12 - width;
    left = left.clamp(0.0, math.max(0.0, layout.size.width - width));
    final top = plot.top;
    final box = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, top, width, height),
      const Radius.circular(8),
    );
    canvas.drawRRect(box, Paint()..color = tooltipBackground);
    value.paint(canvas, Offset(left + pad, top + pad));
    date.paint(canvas, Offset(left + pad, top + pad + value.height + 2));
  }

  @override
  bool shouldRepaint(_ProgressChartPainter old) =>
      old.layout.points != layout.points ||
      old.layout.size != layout.size ||
      old.selected != selected ||
      old.series != series;
}
