import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pesa_peso/data/exercises_repository.dart';
import 'package:pesa_peso/data/sessions_repository.dart';
import 'package:pesa_peso/data/workouts_repository.dart';
import 'package:pesa_peso/domain/exercise.dart';
import 'package:pesa_peso/domain/workout.dart';
import 'package:pesa_peso/main.dart';

import 'support/fake_media_service.dart';

const _library = [
  Exercise(
    id: 'e1',
    name: 'Supino reto',
    activation: 'Peitoral',
    isBuiltIn: true,
  ),
  Exercise(
    id: 'e2',
    name: 'Rosca direta',
    activation: 'Bíceps',
    isBuiltIn: true,
  ),
  Exercise(
    id: 'e3',
    name: 'Agachamento',
    activation: 'Quadríceps',
    isBuiltIn: true,
  ),
];

late WorkoutsRepository _workouts;
late ExercisesRepository _exercises;

Future<void> _openApp(
  WidgetTester tester, [
  List<Workout> initial = const [],
]) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  _workouts = WorkoutsRepository(initial);
  _exercises = ExercisesRepository(_library);
  await tester.pumpWidget(
    PesaPesoApp(
      workouts: _workouts,
      exercises: _exercises,
      sessions: SessionsRepository(),
      mediaService: FakeMediaService(),
    ),
  );
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  // Ao digitar, o campo rola até o cursor (animação curta): espera ela
  // terminar e solta o foco antes de rolar até o alvo.
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _tapText(WidgetTester tester, String text) =>
    _tap(tester, find.text(text));

void main() {
  group('WorkoutsRepository', () {
    test('cria, edita e exclui sem repetir exercícios', () {
      final repo = WorkoutsRepository();
      final w = repo.create(title: '  Treino A ', exerciseIds: ['a', 'b', 'a']);
      expect(w.title, 'Treino A');
      expect(w.exerciseIds, ['a', 'b']);

      repo.update(w.copyWith(title: 'Treino B', exerciseIds: ['b', 'a']));
      expect(repo.byId(w.id)!.title, 'Treino B');
      expect(repo.byId(w.id)!.exerciseIds, ['b', 'a']);

      expect(repo.remove(w.id)?.id, w.id);
      expect(repo.all, isEmpty);
    });
  });

  testWidgets('cria um treino escolhendo exercícios da lista', (tester) async {
    await _openApp(tester);
    await _tapText(tester, 'Novo treino');
    expect(find.text('Criar treino'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Título'),
      'Treino A',
    );
    await _tapText(tester, 'Adicionar exercícios');

    // Pesquisa e marca dois exercícios, na ordem do toque.
    await tester.enterText(find.byType(SearchBar), 'rosca');
    await tester.pumpAndSettle();
    await _tapText(tester, 'Rosca direta');
    await tester.enterText(find.byType(SearchBar), '');
    await tester.pumpAndSettle();
    await _tapText(tester, 'Supino reto');
    await _tapText(tester, 'Concluir (2 exercícios)');

    expect(find.text('1. Rosca direta'), findsOneWidget);
    expect(find.text('2. Supino reto'), findsOneWidget);

    await _tapText(tester, 'Criar treino');
    expect(_workouts.all.single.title, 'Treino A');
    expect(_workouts.all.single.exerciseIds, ['e2', 'e1']);
    expect(find.text('Treino A'), findsOneWidget);
    expect(find.text('2 exercícios'), findsOneWidget);
  });

  testWidgets('exige título e pelo menos um exercício', (tester) async {
    await _openApp(tester);
    await _tapText(tester, 'Novo treino');
    await _tapText(tester, 'Criar treino');

    expect(find.text('Informe o título do treino.'), findsOneWidget);
    expect(find.text('Adicione pelo menos um exercício.'), findsOneWidget);
    expect(_workouts.all, isEmpty);
  });

  testWidgets('cria um exercício novo pela tela de escolha', (tester) async {
    await _openApp(tester);
    await _tapText(tester, 'Novo treino');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Título'),
      'Treino B',
    );
    await _tapText(tester, 'Adicionar exercícios');

    await tester.enterText(find.byType(SearchBar), 'Prancha');
    await tester.pumpAndSettle();
    await _tapText(tester, 'Criar "Prancha"');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Ativação'),
      'Abdômen',
    );
    await _tapText(tester, 'Criar exercício');

    // Volta para a escolha com o exercício criado já marcado.
    await _tapText(tester, 'Concluir (1 exercício)');
    expect(find.text('1. Prancha'), findsOneWidget);
    await _tapText(tester, 'Criar treino');
    expect(
      _exercises.byId(_workouts.all.single.exerciseIds.single)!.name,
      'Prancha',
    );
  });

  testWidgets('edita, remove exercício e exclui pelo menu', (tester) async {
    await _openApp(tester, const [
      Workout(id: 'w1', title: 'Treino A', exerciseIds: ['e1', 'e2']),
    ]);
    await _tap(tester, find.byTooltip('Opções de Treino A'));
    await _tapText(tester, 'Editar');

    expect(find.text('Editar treino'), findsOneWidget);
    await _tap(tester, find.byTooltip('Remover Supino reto'));
    expect(find.text('1. Rosca direta'), findsOneWidget);
    await _tapText(tester, 'Salvar alterações');
    expect(_workouts.byId('w1')!.exerciseIds, ['e2']);
    expect(find.text('1 exercício'), findsOneWidget);

    await _tap(tester, find.byTooltip('Opções de Treino A'));
    await _tapText(tester, 'Excluir');
    await _tap(tester, find.widgetWithText(FilledButton, 'Excluir'));
    expect(_workouts.all, isEmpty);
    expect(find.text('Nenhum treino criado'), findsOneWidget);
  });

  testWidgets('pede confirmação antes de descartar alterações', (tester) async {
    await _openApp(tester);
    await _tapText(tester, 'Novo treino');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Título'),
      'Rascunho',
    );
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Descartar alterações?'), findsOneWidget);
    await _tapText(tester, 'Descartar');
    expect(find.text('Nenhum treino criado'), findsOneWidget);
    expect(_workouts.all, isEmpty);
  });

  testWidgets('ignora exercícios excluídos da biblioteca', (tester) async {
    await _openApp(tester, const [
      Workout(id: 'w1', title: 'Treino A', exerciseIds: ['e1', 'e2']),
    ]);
    expect(find.text('2 exercícios'), findsOneWidget);
    _exercises.remove('e1');
    await tester.pumpAndSettle();
    expect(find.text('1 exercício'), findsOneWidget);
  });
}
