import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:muscle_selector/muscle_selector.dart';

import 'package:pesa_peso/data/exercise_catalog.dart';
import 'package:pesa_peso/data/exercises_repository.dart';
import 'package:pesa_peso/data/sessions_repository.dart';
import 'package:pesa_peso/domain/exercise.dart';
import 'package:pesa_peso/domain/muscle_group.dart';
import 'package:pesa_peso/domain/workout.dart';
import 'package:pesa_peso/screens/exercises/exercise_form_screen.dart';
import 'package:pesa_peso/screens/session/workout_session_screen.dart';
import 'package:pesa_peso/screens/widgets/muscle_map.dart';

import 'support/fake_media_service.dart';

const _bench = Exercise(
  id: 'e1',
  name: 'Supino reto',
  activation: 'Peitoral, tríceps',
  muscles: {MuscleGroup.chest, MuscleGroup.triceps, MuscleGroup.shoulders},
);
const _curl = Exercise(
  id: 'e2',
  name: 'Rosca direta',
  activation: 'Bíceps',
  muscles: {MuscleGroup.biceps, MuscleGroup.forearms},
);

void _phoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Chips de "Músculos treinados" (com a contagem de séries).
Finder _trainedChip(String text) =>
    find.descendant(of: find.byType(Chip), matching: find.text(text));

void main() {
  group('MuscleGroup', () {
    test('converte os ids do SVG do pacote em grupos', () {
      expect(MuscleGroup.fromMapId('chest1'), MuscleGroup.chest);
      expect(MuscleGroup.fromMapId('upper_back2'), MuscleGroup.upperBack);
      expect(MuscleGroup.fromMapId('lower_back'), MuscleGroup.lowerBack);
      expect(MuscleGroup.fromMapId('harmstrings1'), MuscleGroup.hamstrings);
      expect(MuscleGroup.fromMapId('forearm4'), MuscleGroup.forearms);
      expect(MuscleGroup.fromMapId('human_body'), isNull);
    });

    test('ordena de cima para baixo no corpo', () {
      expect(
        MuscleGroup.sorted({MuscleGroup.calves, MuscleGroup.chest}),
        [MuscleGroup.chest, MuscleGroup.calves],
      );
    });
  });

  group('catálogo', () {
    TestWidgetsFlutterBinding.ensureInitialized();

    test('todo exercício do catálogo tem músculos no mapa', () async {
      final catalog = await ExerciseCatalog.load(rootBundle);
      expect(catalog.every((e) => e.muscles.isNotEmpty), isTrue);

      // "3/4 sit-up": abs, hip flexors (fora do mapa), lower back.
      final sitUp = catalog.firstWhere((e) => e.id == 'ds0001');
      expect(sitUp.muscles, {MuscleGroup.abs, MuscleGroup.lowerBack});
    });
  });

  testWidgets('o mapa do pacote carrega e mostra os grupos marcados',
      (tester) async {
    _phoneViewport(tester);
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: MuscleMap(selected: {MuscleGroup.chest})),
    ));
    // O SVG do pacote é lido do bundle fora do relógio falso do teste.
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 500)));
    await tester.pump();

    final map = tester.widget<MusclePickerMap>(find.byType(MusclePickerMap));
    expect(map.initialSelectedGroups, ['chest']);
    expect(map.isEditing, isTrue); // sem onChanged: só exibe
    expect(
        find.bySemanticsLabel('Mapa do corpo: Peitoral'), findsOneWidget);
  });

  testWidgets('marca os músculos do exercício no formulário', (tester) async {
    _phoneViewport(tester);
    final repository = ExercisesRepository();
    await tester.pumpWidget(MaterialApp(
      home: ExerciseFormScreen(
        exercises: repository,
        mediaService: FakeMediaService(),
        initialName: 'Supino inclinado',
      ),
    ));
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Ativação'), 'Peitoral superior');

    await _tap(tester, find.widgetWithText(FilterChip, 'Peitoral'));
    await _tap(tester, find.widgetWithText(FilterChip, 'Ombros'));
    await _tap(tester, find.widgetWithText(FilterChip, 'Ombros')); // desmarca
    await _tap(tester, find.widgetWithText(FilterChip, 'Tríceps'));
    // O mapa recebe a seleção nova.
    expect(
      tester
          .widget<MusclePickerMap>(find.byType(MusclePickerMap))
          .initialSelectedGroups,
      ['chest', 'triceps'],
    );

    await _tap(tester, find.text('Criar exercício'));
    expect(repository.all.single.muscles,
        {MuscleGroup.chest, MuscleGroup.triceps});
  });

  testWidgets('treino: músculos treinados começam vazios e enchem a cada '
      'série concluída', (tester) async {
    _phoneViewport(tester);
    await tester.pumpWidget(MaterialApp(
      home: WorkoutSessionScreen(
        workout: const Workout(
            id: 'w1', title: 'Treino A', exerciseIds: ['e1', 'e2']),
        exercises: ExercisesRepository(const [_bench, _curl]),
        sessions: SessionsRepository(),
      ),
    ));
    await tester.pump();

    expect(find.text('Músculos treinados'), findsOneWidget);
    expect(find.textContaining('Conclua uma série'), findsOneWidget);
    expect(
      tester
          .widget<MusclePickerMap>(find.byType(MusclePickerMap))
          .initialSelectedGroups,
      isEmpty,
    );

    // Série do supino concluída: peitoral, ombros e tríceps.
    await tester.enterText(find.byKey(const Key('reps-e1-0')), '10');
    await _tap(tester, find.byKey(const Key('done-e1-0')));
    expect(_trainedChip('Peitoral · 1 série'), findsOneWidget);
    expect(_trainedChip('Ombros · 1 série'), findsOneWidget);
    expect(_trainedChip('Tríceps · 1 série'), findsOneWidget);
    expect(find.textContaining('Bíceps'), findsNothing);
    expect(
      tester
          .widget<MusclePickerMap>(find.byType(MusclePickerMap))
          .initialSelectedGroups,
      ['shoulders', 'chest', 'triceps'],
    );

    // Segunda série do supino conta mais uma.
    await _tap(tester, find.text('Adicionar série').first);
    await _tap(tester, find.byKey(const Key('done-e1-1')));
    expect(_trainedChip('Peitoral · 2 séries'), findsOneWidget);

    // Rosca: bíceps e antebraços entram.
    await tester.enterText(find.byKey(const Key('reps-e2-0')), '12');
    await _tap(tester, find.byKey(const Key('done-e2-0')));
    expect(_trainedChip('Bíceps · 1 série'), findsOneWidget);
    expect(_trainedChip('Antebraços · 1 série'), findsOneWidget);

    // Desmarcar a série tira os músculos que só ela marcava.
    await _tap(tester, find.byKey(const Key('done-e2-0')));
    expect(find.textContaining('Bíceps'), findsNothing);
    expect(_trainedChip('Peitoral · 2 séries'), findsOneWidget);
  });
}
