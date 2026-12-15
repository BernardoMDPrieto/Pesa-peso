import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pesa_peso/data/exercises_repository.dart';
import 'package:pesa_peso/data/sessions_repository.dart';
import 'package:pesa_peso/domain/exercise.dart';
import 'package:pesa_peso/domain/muscle_group.dart';
import 'package:pesa_peso/domain/workout_session.dart';
import 'package:pesa_peso/screens/calendar/calendar_screen.dart';
import 'package:pesa_peso/screens/calendar/date_labels.dart';

/// "Hoje" nos testes: quarta-feira, 16/12/2026.
final _now = DateTime(2026, 12, 16, 10);

WorkoutSession _session(String id, String title, DateTime start, int minutes,
        [List<SessionSet> sets = const []]) =>
    WorkoutSession(
      id: id,
      workoutId: 'w-$title',
      workoutTitle: title,
      startedAt: start,
      finishedAt: start.add(Duration(minutes: minutes)),
      sets: sets,
    );

final _history = [
  // Segunda desta semana.
  _session('s1', 'Treino A', DateTime(2026, 12, 14, 18), 52, const [
    SessionSet(exerciseId: 'e1', load: 20, reps: 10),
    SessionSet(exerciseId: 'e1', load: 22.5, reps: 8),
    SessionSet(exerciseId: 'e2', load: 0, reps: 12),
  ]),
  // Dois treinos na quarta (hoje).
  _session('s2', 'Treino B', DateTime(2026, 12, 16, 7), 40),
  _session('s3', 'Treino C', DateTime(2026, 12, 16, 19), 75),
  // Quinta da semana passada.
  _session('s4', 'Treino D', DateTime(2026, 12, 10, 18), 30),
];

late SessionsRepository _sessions;

Future<void> _open(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  _sessions = SessionsRepository(_history);
  await tester.pumpWidget(MaterialApp(
    home: CalendarScreen(
      sessions: _sessions,
      exercises: ExercisesRepository(const [
        Exercise(
          id: 'e1',
          name: 'Supino reto',
          activation: 'Peitoral',
          muscles: {MuscleGroup.chest, MuscleGroup.triceps},
        ),
        Exercise(
          id: 'e2',
          name: 'Flexão',
          activation: 'Peitoral',
          muscles: {MuscleGroup.chest},
        ),
      ]),
      clock: () => _now,
    ),
  ));
}

Finder _day(String label) => find.bySemanticsLabel(label);

void main() {
  group('datas', () {
    test('semana começa na segunda', () {
      expect(weekStart(DateTime(2026, 12, 16)), DateTime(2026, 12, 14));
      expect(weekStart(DateTime(2026, 12, 20, 23)), DateTime(2026, 12, 14));
      expect(weekStart(DateTime(2026, 12, 14)), DateTime(2026, 12, 14));
    });

    test('textos em pt-BR', () {
      expect(weekRange(DateTime(2026, 12, 14)), '14 – 20 de dez. de 2026');
      expect(weekRange(DateTime(2026, 11, 30)),
          '30 de nov. – 6 de dez. de 2026');
      expect(weekRange(DateTime(2026, 12, 28)),
          '28 de dez. de 2026 – 3 de jan. de 2027');
      expect(weekdayLong(DateTime(2026, 12, 20)), 'Domingo');
      expect(timeOfDay(DateTime(2026, 1, 1, 7, 5)), '07:05');
      expect(shortDuration(const Duration(minutes: 52)), '52 min');
      expect(shortDuration(const Duration(minutes: 65)), '1 h 05 min');
      expect(shortDuration(const Duration(seconds: 20)), 'menos de 1 min');
    });
  });

  testWidgets('mostra os dias da semana e quais foram treinados',
      (tester) async {
    await _open(tester);

    expect(find.text('Esta semana'), findsOneWidget);
    expect(find.text('14 – 20 de dez. de 2026 · 2 dias treinados'),
        findsOneWidget);
    expect(_day('Segunda-feira, 14 de dez.: treinou'), findsOneWidget);
    expect(_day('Terça-feira, 15 de dez.: sem treino'), findsOneWidget);
    expect(_day('Quarta-feira, 16 de dez., hoje: treinou'), findsOneWidget);
    expect(_day('Domingo, 20 de dez.: sem treino'), findsOneWidget);

    // Qual treino foi feito em cada dia.
    expect(find.text('Treino A'), findsOneWidget);
    expect(find.text('18:00 · 52 min · 3 séries'), findsOneWidget);
    expect(find.text('Treino B'), findsOneWidget);
    expect(find.text('Treino C'), findsOneWidget);
    expect(find.text('Treino D'), findsNothing);

    // Não dá para ir para semanas futuras.
    final next = tester.widget<IconButton>(
        find.widgetWithIcon(IconButton, Icons.chevron_right));
    expect(next.onPressed, isNull);
    expect(find.text('Hoje'), findsWidgets); // marcação do dia de hoje
    expect(find.widgetWithText(TextButton, 'Hoje'), findsNothing);
  });

  testWidgets('navega entre semanas e volta para hoje', (tester) async {
    await _open(tester);

    await tester.tap(find.byTooltip('Semana anterior'));
    await tester.pumpAndSettle();
    expect(find.text('Semana passada'), findsOneWidget);
    expect(find.text('7 – 13 de dez. de 2026 · 1 dia treinado'),
        findsOneWidget);
    expect(_day('Quinta-feira, 10 de dez.: treinou'), findsOneWidget);
    expect(find.text('Treino D'), findsOneWidget);
    expect(find.text('Treino A'), findsNothing);

    await tester.tap(find.byTooltip('Semana anterior'));
    await tester.pumpAndSettle();
    expect(find.text('Nenhum treino nesta semana'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Hoje'));
    await tester.pumpAndSettle();
    expect(find.text('Esta semana'), findsOneWidget);
  });

  testWidgets('abre o treino do dia com séries e músculos', (tester) async {
    await _open(tester);
    await tester.tap(find.text('Treino A'));
    await tester.pumpAndSettle();

    expect(find.text('Segunda-feira, 14 de dez. de 2026'), findsOneWidget);
    expect(find.text('18:00 – 18:52 · 52 min · 3 séries'), findsOneWidget);
    expect(find.text('Supino reto'), findsOneWidget);
    expect(find.text('20 kg × 10'), findsOneWidget);
    expect(find.text('22,5 kg × 8'), findsOneWidget);
    expect(find.text('Peso do corpo × 12'), findsOneWidget);
    expect(find.text('Peitoral · 3 séries'), findsOneWidget);
    expect(find.text('Tríceps · 2 séries'), findsOneWidget);
  });

  testWidgets('treino finalizado aparece na hora', (tester) async {
    await _open(tester);
    expect(_day('Terça-feira, 15 de dez.: sem treino'), findsOneWidget);

    _sessions.save(
      workoutId: 'w',
      workoutTitle: 'Treino E',
      startedAt: DateTime(2026, 12, 15, 8),
      finishedAt: DateTime(2026, 12, 15, 9),
      sets: const [],
    );
    await tester.pump();
    expect(_day('Terça-feira, 15 de dez.: treinou'), findsOneWidget);
    expect(find.text('Treino E'), findsOneWidget);
  });
}
