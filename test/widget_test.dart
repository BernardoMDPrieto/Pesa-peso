import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pesa_peso/data/exercises_repository.dart';
import 'package:pesa_peso/data/sessions_repository.dart';
import 'package:pesa_peso/data/workouts_repository.dart';
import 'package:pesa_peso/domain/exercise.dart';
import 'package:pesa_peso/domain/workout.dart';
import 'package:pesa_peso/main.dart';

import 'support/fake_media_service.dart';

PesaPesoApp _app({WorkoutsRepository? workouts}) => PesaPesoApp(
  workouts: workouts ?? WorkoutsRepository(),
  exercises: ExercisesRepository([
    for (final id in ['a', 'b', 'c', 'd'])
      Exercise(id: id, name: id, activation: id),
  ]),
  sessions: SessionsRepository(),
  mediaService: FakeMediaService(),
);

void main() {
  testWidgets('abre na aba Treinos com estado vazio', (tester) async {
    await tester.pumpWidget(_app());

    expect(find.text('Nenhum treino criado'), findsOneWidget);
    expect(find.text('Novo treino'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('lista treinos com a quantidade de exercícios', (tester) async {
    final repository = WorkoutsRepository(const [
      Workout(id: '1', title: 'Treino A', exerciseIds: ['a', 'b', 'c']),
      Workout(id: '2', title: 'Treino B', exerciseIds: ['d']),
    ]);
    await tester.pumpWidget(_app(workouts: repository));

    expect(find.text('Treino A'), findsOneWidget);
    expect(find.text('3 exercícios'), findsOneWidget);
    expect(find.text('1 exercício'), findsOneWidget);

    repository.add(const Workout(id: '3', title: 'Treino C'));
    await tester.pump();
    expect(find.text('Treino C'), findsOneWidget);
  });

  testWidgets('troca de aba pela barra inferior', (tester) async {
    await tester.pumpWidget(_app());

    await tester.tap(find.text('Semanas'));
    await tester.pumpAndSettle();
    expect(find.text('Os dias treinados aparecerão aqui.'), findsOneWidget);
  });
}
