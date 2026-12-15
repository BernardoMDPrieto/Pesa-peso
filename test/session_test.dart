import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pesa_peso/data/exercises_repository.dart';
import 'package:pesa_peso/data/sessions_repository.dart';
import 'package:pesa_peso/data/workouts_repository.dart';
import 'package:pesa_peso/domain/exercise.dart';
import 'package:pesa_peso/domain/workout.dart';
import 'package:pesa_peso/domain/workout_session.dart';
import 'package:pesa_peso/main.dart';
import 'package:pesa_peso/screens/session/workout_session_screen.dart';

import 'support/fake_media_service.dart';

const _library = [
  Exercise(id: 'e1', name: 'Supino reto', activation: 'Peitoral'),
  Exercise(id: 'e2', name: 'Rosca direta', activation: 'Bíceps'),
];
const _workout = Workout(
  id: 'w1',
  title: 'Treino A',
  exerciseIds: ['e1', 'e2'],
);

late SessionsRepository _sessions;
late DateTime _now;
WorkoutSession? _result;
bool _popped = false;

/// Abre a tela de execução por cima de uma tela vazia, com relógio falso.
Future<void> _openSession(
  WidgetTester tester, {
  List<WorkoutSession> history = const [],
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  _sessions = SessionsRepository(history);
  _now = DateTime(2026, 12, 15, 18);
  _result = null;
  _popped = false;
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () async {
                _result = await Navigator.of(context).push(
                  MaterialPageRoute<WorkoutSession>(
                    builder: (_) => WorkoutSessionScreen(
                      workout: _workout,
                      exercises: ExercisesRepository(_library),
                      sessions: _sessions,
                      clock: () => _now,
                    ),
                  ),
                );
                _popped = true;
              },
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('abrir'));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _fillSet(
  WidgetTester tester,
  String exerciseId,
  int index, {
  String? load,
  String? reps,
}) async {
  if (load != null) {
    final field = find.byKey(Key('load-$exerciseId-$index'));
    await tester.ensureVisible(field);
    await tester.enterText(field, load);
  }
  if (reps != null) {
    final field = find.byKey(Key('reps-$exerciseId-$index'));
    await tester.ensureVisible(field);
    await tester.enterText(field, reps);
  }
  await tester.pump();
}

Future<void> _markDone(WidgetTester tester, String exerciseId, int index) =>
    _tap(tester, find.byKey(Key('done-$exerciseId-$index')));

void main() {
  group('formatação', () {
    test('carga aceita vírgula, vazio é 0 e recusa inválidos', () {
      expect(parseLoad('22,5'), 22.5);
      expect(parseLoad('20.25'), 20.25);
      expect(parseLoad(''), 0);
      expect(parseLoad('1,2,3'), isNull);
      expect(parseLoad('5000'), isNull);
      expect(formatLoad(20), '20');
      expect(formatLoad(2.5), '2,5');
      expect(formatLoad(1.25), '1,25');
    });

    test('repetições e cronômetro', () {
      expect(parseReps('10'), 10);
      expect(parseReps('0'), isNull);
      expect(parseReps(''), isNull);
      expect(formatElapsed(const Duration(minutes: 5, seconds: 9)), '05:09');
      expect(
        formatElapsed(const Duration(hours: 1, minutes: 2, seconds: 3)),
        '1:02:03',
      );
    });
  });

  testWidgets('cronômetro conta desde o início', (tester) async {
    await _openSession(tester);
    expect(find.text('00:00'), findsOneWidget);

    _now = _now.add(const Duration(minutes: 1, seconds: 5));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('01:05'), findsOneWidget);
  });

  testWidgets('adiciona séries à vontade e salva as feitas', (tester) async {
    await _openSession(tester);
    // Cada exercício começa com uma série.
    expect(find.byKey(const Key('reps-e1-0')), findsOneWidget);
    expect(find.byKey(const Key('reps-e1-1')), findsNothing);

    await _fillSet(tester, 'e1', 0, load: '20', reps: '10');
    await _markDone(tester, 'e1', 0);
    // A nova série repete os valores da anterior.
    await _tap(tester, find.text('Adicionar série').first);
    await _tap(tester, find.text('Adicionar série').first);
    expect(find.byKey(const Key('reps-e1-2')), findsOneWidget);
    await _fillSet(tester, 'e1', 1, load: '22,5', reps: '8');
    await _markDone(tester, 'e1', 1);
    // A terceira série fica sem marcar e é descartada.

    await _fillSet(tester, 'e2', 0, reps: '12'); // sem carga = 0 kg
    await _markDone(tester, 'e2', 0);
    expect(find.text('2 de 3 séries feitas'), findsOneWidget);
    expect(find.text('1 de 1 série feita'), findsOneWidget);

    _now = _now.add(const Duration(minutes: 42));
    await _tap(tester, find.text('Finalizar treino (3 séries)'));
    expect(find.text('Finalizar treino?'), findsOneWidget);
    expect(
      find.textContaining('1 série não marcada será descartada'),
      findsOneWidget,
    );
    await _tap(tester, find.text('Finalizar'));

    final session = _sessions.all.single;
    expect(_result, same(session));
    expect(session.workoutTitle, 'Treino A');
    expect(session.duration, const Duration(minutes: 42));
    expect(
      [for (final s in session.sets) '${s.exerciseId} ${s.load}x${s.reps}'],
      ['e1 20.0x10', 'e1 22.5x8', 'e2 0.0x12'],
    );
  });

  testWidgets('remove série e não marca série sem repetições', (tester) async {
    await _openSession(tester);
    await _tap(tester, find.text('Adicionar série').first);
    await _tap(tester, find.byKey(const Key('remove-e1-0')));
    expect(find.byKey(const Key('reps-e1-1')), findsNothing);

    await _markDone(tester, 'e1', 0);
    expect(find.text('Informe'), findsOneWidget);
    expect(find.text('0 de 1 série feita'), findsNWidgets(2));
  });

  testWidgets('séries feitas continuam editáveis até finalizar', (
    tester,
  ) async {
    await _openSession(tester);
    await _fillSet(tester, 'e1', 0, load: '20', reps: '10');
    await _markDone(tester, 'e1', 0);
    await _fillSet(tester, 'e1', 0, reps: '11');

    await _tap(tester, find.text('Finalizar treino (1 série)'));
    await _tap(tester, find.text('Finalizar'));
    expect(_sessions.all.single.sets.single.reps, 11);
  });

  testWidgets('sugere as séries da última sessão', (tester) async {
    await _openSession(
      tester,
      history: [
        WorkoutSession(
          id: 's1',
          workoutId: 'w1',
          workoutTitle: 'Treino A',
          startedAt: DateTime(2026, 12, 10, 18),
          finishedAt: DateTime(2026, 12, 10, 19),
          sets: const [
            SessionSet(exerciseId: 'e1', load: 30, reps: 10),
            SessionSet(exerciseId: 'e1', load: 32.5, reps: 8),
          ],
        ),
      ],
    );
    expect(find.text('0 de 2 séries feitas'), findsOneWidget);
    expect(find.widgetWithText(TextField, '32,5'), findsOneWidget);
  });

  testWidgets('sem séries feitas, finalizar oferece descartar', (tester) async {
    await _openSession(tester);
    await _tap(tester, find.text('Finalizar treino'));
    expect(find.text('Nenhuma série feita'), findsOneWidget);
    await _tap(tester, find.text('Descartar treino'));
    expect(_popped, isTrue);
    expect(_result, isNull);
    expect(_sessions.all, isEmpty);
  });

  testWidgets('voltar pede confirmação', (tester) async {
    await _openSession(tester);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Sair do treino?'), findsOneWidget);
    await _tap(tester, find.text('Continuar treino'));
    expect(find.text('Treino A'), findsOneWidget);
    expect(_popped, isFalse);
  });

  testWidgets('inicia pela lista de treinos e avisa que salvou', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final sessions = SessionsRepository();
    await tester.pumpWidget(
      PesaPesoApp(
        workouts: WorkoutsRepository(const [_workout]),
        exercises: ExercisesRepository(_library),
        sessions: sessions,
        mediaService: FakeMediaService(),
      ),
    );
    await _tap(tester, find.byTooltip('Iniciar Treino A'));
    await _fillSet(tester, 'e1', 0, load: '20', reps: '10');
    await _markDone(tester, 'e1', 0);
    await _tap(tester, find.text('Finalizar treino (1 série)'));
    await _tap(tester, find.text('Finalizar'));

    expect(sessions.all, hasLength(1));
    expect(find.textContaining('Treino salvo: 1 série'), findsOneWidget);
  });
}
