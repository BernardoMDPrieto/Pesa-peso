import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pesa_peso/data/exercises_repository.dart';
import 'package:pesa_peso/data/sessions_repository.dart';
import 'package:pesa_peso/domain/exercise.dart';
import 'package:pesa_peso/domain/exercise_progress.dart';
import 'package:pesa_peso/domain/workout.dart';
import 'package:pesa_peso/domain/workout_session.dart';
import 'package:pesa_peso/screens/exercises/exercise_detail_screen.dart';
import 'package:pesa_peso/screens/exercises/widgets/progress_chart.dart';
import 'package:pesa_peso/screens/session/workout_session_screen.dart';

import 'support/fake_media_service.dart';

WorkoutSession _session(String id, DateTime start, List<SessionSet> sets) =>
    WorkoutSession(
      id: id,
      workoutId: 'w1',
      workoutTitle: 'Treino A',
      startedAt: start,
      finishedAt: start.add(const Duration(hours: 1)),
      sets: sets,
    );

SessionSet _bench(double load, int reps) =>
    SessionSet(exerciseId: 'e1', load: load, reps: reps);

/// Supino em 4 treinos (o primeiro há mais de 3 meses) e outro exercício.
final _history = [
  _session('s1', DateTime(2026, 8, 10, 18), [_bench(20, 10), _bench(20, 8)]),
  _session('s2', DateTime(2026, 11, 10, 18), [
    _bench(25, 10),
    const SessionSet(exerciseId: 'e2', load: 10, reps: 12),
  ]),
  _session('s3', DateTime(2026, 12, 4, 18), [_bench(27.5, 8), _bench(30, 5)]),
  _session('s4', DateTime(2026, 12, 14, 18), [_bench(30, 6), _bench(25, 10)]),
];

final _now = DateTime(2026, 12, 16, 10);

Future<void> _openDetail(
  WidgetTester tester, {
  List<WorkoutSession>? sessions,
  String exerciseId = 'e1',
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: ExerciseDetailScreen(
        exercises: ExercisesRepository(const [
          Exercise(id: 'e1', name: 'Supino reto', activation: 'Peitoral'),
          Exercise(id: 'e3', name: 'Barra fixa', activation: 'Dorsais'),
        ]),
        sessions: SessionsRepository(sessions ?? _history),
        mediaService: FakeMediaService(),
        exerciseId: exerciseId,
        clock: () => _now,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Valor da coluna da direita do histórico (o da métrica escolhida).
Finder _historyValue(String text) => find.text(text);

void main() {
  group('métricas', () {
    final history = exerciseHistory('e1', _history);

    test('pega só as séries do exercício, em ordem de data', () {
      expect(history.map((e) => e.session.id), ['s1', 's2', 's3', 's4']);
      expect(history[1].sets, hasLength(1));
      expect(exerciseHistory('e9', _history), isEmpty);
    });

    test('carga máxima, 1RM, volume e repetições por treino', () {
      final last = history.last; // 30×6 e 25×10
      expect(last.valueOf(ProgressMetric.maxLoad), 30);
      expect(last.valueOf(ProgressMetric.volume), 30 * 6 + 25 * 10);
      expect(last.valueOf(ProgressMetric.maxReps), 10);
      // Epley: 30 × (1 + 6/30) = 36; 25 × (1 + 10/30) ≈ 33,3.
      expect(last.valueOf(ProgressMetric.oneRepMax), closeTo(36, 1e-9));
      expect(estimatedOneRepMax(100, 1), 100);
    });

    test('abre em repetições quando o exercício nunca teve carga', () {
      final pullUps = exerciseHistory('e3', [
        _session('x', DateTime(2026, 12, 1), const [
          SessionSet(exerciseId: 'e3', load: 0, reps: 8),
        ]),
      ]);
      expect(defaultMetricFor(pullUps), ProgressMetric.maxReps);
      expect(defaultMetricFor(history), ProgressMetric.maxLoad);
    });
  });

  test('marcas do eixo Y em números redondos', () {
    expect(niceTicks(20, 30), [20, 22.5, 25, 27.5, 30]);
    expect(niceTicks(0, 95), [0, 25, 50, 75, 100]);
    expect(niceTicks(12, 12), [10, 11, 12, 13, 14]);
    // Nunca negativo para dados positivos.
    expect(niceTicks(0.5, 3).first, 0);
  });

  testWidgets('mostra destaques, gráfico e histórico do exercício', (
    tester,
  ) async {
    await _openDetail(tester);

    expect(find.text('Evolução'), findsOneWidget);
    // Recorde: a série mais pesada (30 kg; desempate por reps: ×6).
    expect(find.text('Recorde de carga'), findsOneWidget);
    expect(find.text('30 kg'), findsWidgets);
    expect(find.text('× 6 · 14 dez'), findsOneWidget);
    expect(find.text('Feito em'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);

    // Gráfico de carga máxima, todos os treinos.
    expect(find.text('Carga máxima por treino'), findsOneWidget);
    expect(find.text('+10 kg desde 10 de ago.'), findsOneWidget);
    final chart = tester.widget<ProgressChart>(find.byType(ProgressChart));
    expect(chart.points.map((p) => p.value), [20, 25, 30, 30]);
    await tester.ensureVisible(find.byType(ProgressChart));
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel(RegExp(r'^Gráfico de carga máxima: 4 treinos')),
      findsOneWidget,
    );

    // Histórico (mais recente primeiro) com as séries e o valor.
    await tester.ensureVisible(find.text('Histórico'));
    expect(find.text('14 de dez. · Treino A'), findsOneWidget);
    expect(find.text('30 kg × 6  ·  25 kg × 10'), findsOneWidget);
  });

  testWidgets('troca a métrica do gráfico', (tester) async {
    await _openDetail(tester);
    await _tap(tester, find.text('Volume'));

    expect(find.text('Volume (carga × reps) por treino'), findsOneWidget);
    final chart = tester.widget<ProgressChart>(find.byType(ProgressChart));
    expect(chart.points.map((p) => p.value), [360, 250, 370, 430]);
    expect(_historyValue('430 kg'), findsOneWidget);

    await _tap(tester, find.text('1RM'));
    expect(find.text('1RM estimado por treino'), findsOneWidget);
    expect(_historyValue('36 kg'), findsOneWidget);
  });

  testWidgets('filtra por período', (tester) async {
    await _openDetail(tester);
    await _tap(tester, find.text('3M'));

    final chart = tester.widget<ProgressChart>(find.byType(ProgressChart));
    expect(chart.points, hasLength(3)); // agosto ficou de fora
    expect(find.text('+5 kg desde 10 de nov.'), findsOneWidget);
    expect(find.text('10 de ago. · Treino A'), findsNothing);

    await _tap(tester, find.text('1M'));
    expect(
      tester.widget<ProgressChart>(find.byType(ProgressChart)).points,
      hasLength(2),
    );

    // Os destaques continuam valendo para todo o histórico.
    expect(find.text('4'), findsOneWidget);
  });

  testWidgets('sem treinos, explica como ver a evolução', (tester) async {
    await _openDetail(tester, exerciseId: 'e3');
    expect(
      find.textContaining('Faça este exercício num treino'),
      findsOneWidget,
    );
    expect(find.byType(ProgressChart), findsNothing);
  });

  testWidgets('atalho no treino em andamento abre a evolução do exercício', (
    tester,
  ) async {
    await _openSession(tester);
    // Série digitada antes de abrir o atalho.
    await tester.enterText(find.byKey(const Key('reps-e1-0')), '7');
    await tester.pump();

    await _tap(tester, find.byTooltip('Ver evolução de Supino reto'));
    expect(find.text('Evolução'), findsOneWidget);
    expect(
      find.textContaining('As séries de hoje entram aqui'),
      findsOneWidget,
    );
    expect(find.text('Recorde de carga'), findsOneWidget);
    final chart = tester.widget<ProgressChart>(find.byType(ProgressChart));
    expect(chart.points.map((p) => p.value), [20, 25, 30, 30]);

    // Fecha e volta ao treino como estava.
    await _tap(tester, find.byTooltip('Fechar'));
    expect(find.byType(ProgressChart), findsNothing);
    expect(find.widgetWithText(TextField, '7'), findsOneWidget);

    // Exercício sem histórico: explica como a evolução aparece.
    await _tap(tester, find.byTooltip('Ver evolução de Barra fixa'));
    expect(
      find.textContaining('Faça este exercício num treino'),
      findsOneWidget,
    );
  });
}

/// Tela de treino em andamento com Supino (com histórico) e Barra fixa.
Future<void> _openSession(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: WorkoutSessionScreen(
        workout: const Workout(
          id: 'w1',
          title: 'Treino A',
          exerciseIds: ['e1', 'e3'],
        ),
        exercises: ExercisesRepository(const [
          Exercise(id: 'e1', name: 'Supino reto', activation: 'Peitoral'),
          Exercise(id: 'e3', name: 'Barra fixa', activation: 'Dorsais'),
        ]),
        sessions: SessionsRepository(_history),
        clock: () => _now,
      ),
    ),
  );
  await tester.pump();
}
