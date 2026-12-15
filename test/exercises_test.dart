import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pesa_peso/data/exercise_catalog.dart';
import 'package:pesa_peso/data/exercises_repository.dart';
import 'package:pesa_peso/data/sessions_repository.dart';
import 'package:pesa_peso/data/workouts_repository.dart';
import 'package:pesa_peso/domain/exercise.dart';
import 'package:pesa_peso/domain/exercise_media.dart';
import 'package:pesa_peso/main.dart';
import 'package:pesa_peso/media/exercise_media_service.dart';
import 'package:pesa_peso/media/media_limits.dart';

import 'support/fake_media_service.dart';

const _benchPress = Exercise(
  id: 'p1',
  name: 'Supino reto',
  activation: 'Peitoral maior, tríceps',
  description: 'Empurre a barra.',
  media: ExerciseMedia(
      type: MediaType.gif, path: 'assets/exercises/gifs/x.gif', isAsset: true),
  isBuiltIn: true,
);
const _curl = Exercise(
  id: 'p2',
  name: 'Rosca direta',
  activation: 'Bíceps',
  description: 'Flexione os braços.',
  isBuiltIn: true,
);

late FakeMediaService _media;

Future<ExercisesRepository> _openExercisesTab(WidgetTester tester,
    [List<Exercise> initial = const [_benchPress, _curl]]) async {
  // Tela de celular (360×800), como no app.
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final repository = ExercisesRepository(initial);
  _media = FakeMediaService();
  await tester.pumpWidget(PesaPesoApp(
    workouts: WorkoutsRepository(),
    exercises: repository,
    sessions: SessionsRepository(),
    mediaService: _media,
  ));
  await tester.tap(find.text('Exercícios'));
  await tester.pumpAndSettle();
  return repository;
}

Future<void> _openNewExerciseForm(WidgetTester tester) async {
  await tester.tap(find.text('Novo exercício'));
  await tester.pumpAndSettle();
}

Future<void> _pickMedia(WidgetTester tester, String optionLabel) async {
  await tester.tap(find.textContaining('Adicionar imagem'));
  await tester.pumpAndSettle();
  await _tapText(tester, optionLabel);
}

/// Rola até o texto (ex.: botão no fim do formulário) e toca nele.
Future<void> _tapText(WidgetTester tester, String text) async {
  // Ao digitar, o campo rola até o cursor (animação curta): espera ela
  // terminar e solta o foco antes de rolar até o alvo.
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text(text));
  await tester.pumpAndSettle();
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

Future<void> _fill(WidgetTester tester, String label, String text) =>
    tester.enterText(find.widgetWithText(TextFormField, label), text);

void main() {
  group('ExerciseCatalog', () {
    TestWidgetsFlutterBinding.ensureInitialized();

    test('carrega o catálogo do dataset com GIFs e nomes únicos', () async {
      final catalog = await ExerciseCatalog.load(rootBundle);
      expect(catalog, hasLength(1324));
      expect(catalog.every((e) => e.isBuiltIn), isTrue);
      expect(catalog.every((e) => e.media?.type == MediaType.gif), isTrue);
      expect(catalog.map((e) => normalize(e.name)).toSet(),
          hasLength(catalog.length));

      final sitUp = catalog.firstWhere((e) => e.id == 'ds0001');
      expect(sitUp.name, '3/4 sit-up');
      expect(sitUp.activation, 'Abs, hip flexors, lower back');
      expect(sitUp.media!.path, 'assets/exercises/gifs/0001-2gPfomN.gif');
      expect(sitUp.thumbnailAsset, 'assets/exercises/thumbs/0001-2gPfomN.jpg');

      // Os arquivos referenciados existem no bundle.
      await rootBundle.load(sitUp.media!.path);
      await rootBundle.load(sitUp.thumbnailAsset!);
    });
  });

  group('ExercisesRepository', () {
    test('busca ignora maiúsculas e acentos, por nome ou ativação', () {
      final repository = ExercisesRepository(const [_benchPress, _curl]);
      expect(repository.search('SUPINO').map((e) => e.id), ['p1']);
      expect(repository.search('biceps').map((e) => e.id), ['p2']);
      expect(repository.search('reto triceps').map((e) => e.id), ['p1']);
      expect(repository.search('   '), hasLength(2));
      expect(repository.search('agachamento'), isEmpty);
    });

    test('lista em ordem alfabética e atualiza após mudanças', () {
      final repository = ExercisesRepository(const [_benchPress, _curl]);
      expect(repository.all.map((e) => e.name), ['Rosca direta', 'Supino reto']);
      repository.add(name: 'Agachamento', activation: 'Quadríceps');
      expect(repository.all.first.name, 'Agachamento');
      expect(repository.search('quadriceps').single.name, 'Agachamento');
    });

    test('detecta nome repetido', () {
      final repository = ExercisesRepository(const [_benchPress, _curl]);
      expect(repository.isNameTaken('  supino RETO '), isTrue);
      expect(repository.isNameTaken('Supino reto', exceptId: 'p1'), isFalse);
    });

    test('lista só os arquivos de mídia do usuário', () {
      final repository = ExercisesRepository(const [_benchPress, _curl]);
      repository.add(
        name: 'Meu exercício',
        activation: 'Core',
        media: const ExerciseMedia(type: MediaType.video, path: 'v.mp4'),
      );
      expect(repository.userMediaPaths, {'v.mp4'});
    });

    test('trocar a mídia descarta a miniatura do catálogo', () {
      const withThumb = Exercise(
        id: 'x',
        name: 'X',
        activation: 'Y',
        media: ExerciseMedia(type: MediaType.gif, path: 'a.gif', isAsset: true),
        thumbnailAsset: 'a.jpg',
      );
      expect(withThumb.copyWith(name: 'Z').thumbnailAsset, 'a.jpg');
      final replaced = withThumb.copyWith(
          media: const ExerciseMedia(type: MediaType.image, path: 'b.jpg'));
      expect(replaced.thumbnailAsset, isNull);
      final removed = withThumb.copyWith(removeMedia: true);
      expect(removed.media, isNull);
      expect(removed.thumbnailAsset, isNull);
    });
  });

  testWidgets('pesquisa filtra a lista', (tester) async {
    await _openExercisesTab(tester);
    expect(find.text('Supino reto'), findsOneWidget);
    expect(find.text('Rosca direta'), findsOneWidget);

    await tester.enterText(find.byType(SearchBar), 'bíceps');
    await tester.pump();
    expect(find.text('Supino reto'), findsNothing);
    expect(find.text('Rosca direta'), findsOneWidget);
  });

  testWidgets('mostra o crédito das imagens do catálogo', (tester) async {
    await _openExercisesTab(tester);
    expect(find.textContaining(ExerciseCatalog.mediaAttribution),
        findsOneWidget);
  });

  testWidgets('abre o detalhe com ativação, descrição e crédito da mídia',
      (tester) async {
    await _openExercisesTab(tester);
    await tester.tap(find.text('Supino reto'));
    await tester.pumpAndSettle();

    expect(find.text('Ativação'), findsOneWidget);
    expect(find.text('Peitoral maior, tríceps'), findsOneWidget);
    expect(find.text('Empurre a barra.'), findsOneWidget);
    expect(find.text(ExerciseCatalog.mediaAttribution), findsOneWidget);
  });

  testWidgets('cria exercício sem mídia e sem descrição', (tester) async {
    final repository = await _openExercisesTab(tester);

    await tester.enterText(find.byType(SearchBar), 'Agachamento búlgaro');
    await tester.pump();
    await tester.tap(find.text('Criar "Agachamento búlgaro"'));
    await tester.pumpAndSettle();

    // Nome já vem preenchido com o texto pesquisado.
    expect(find.widgetWithText(TextFormField, 'Agachamento búlgaro'),
        findsOneWidget);

    // Ativação é obrigatória; descrição não.
    await _tapText(tester, 'Criar exercício');
    expect(find.text('Informe a ativação.'), findsOneWidget);
    expect(find.text('Informe a descrição.'), findsNothing);

    await _fill(tester, 'Ativação', 'Quadríceps, glúteos');
    await _tapText(tester, 'Criar exercício');

    final created = repository.all.singleWhere((e) => !e.isBuiltIn);
    expect(created.name, 'Agachamento búlgaro');
    expect(created.description, isEmpty);
    expect(created.media, isNull);
    expect(find.text('Quadríceps, glúteos'), findsOneWidget);
  });

  testWidgets('cria exercício com vídeo', (tester) async {
    final repository = await _openExercisesTab(tester);
    await _openNewExerciseForm(tester);

    final video = _media.newMedia(MediaType.video);
    _media.nextResult = video;
    await _pickMedia(tester, 'Gravar vídeo');
    expect(_media.picked, [MediaOrigin.cameraVideo]);
    expect(find.text('Trocar'), findsOneWidget);

    await _fill(tester, 'Nome', 'Prancha lateral');
    await _fill(tester, 'Ativação', 'Oblíquos');
    await _tapText(tester, 'Criar exercício');

    final created = repository.all.singleWhere((e) => !e.isBuiltIn);
    expect(created.media, video);
    expect(_media.discarded, isEmpty);
  });

  testWidgets('mostra o motivo quando a mídia é recusada', (tester) async {
    await _openExercisesTab(tester);
    await _openNewExerciseForm(tester);

    _media.nextResult = const MediaRejectedException('O vídeo tem 40 s.');
    await _pickMedia(tester, 'Vídeo da galeria');

    expect(find.text('O vídeo tem 40 s.'), findsOneWidget);
    expect(find.textContaining('Adicionar imagem'), findsOneWidget);
  });

  testWidgets('apaga mídias escolhidas e não salvas', (tester) async {
    await _openExercisesTab(tester);
    await _openNewExerciseForm(tester);

    final first = _media.newMedia();
    final second = _media.newMedia(MediaType.gif);
    _media.nextResult = first;
    await _pickMedia(tester, 'Foto da galeria');
    _media.nextResult = second;
    await _tapText(tester, 'Trocar');
    await _tapText(tester, 'GIF da galeria');

    // Volta sem salvar: as duas mídias escolhidas são apagadas.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(_media.discarded, unorderedEquals([first, second]));
  });

  testWidgets('ao salvar, apaga a mídia antiga trocada', (tester) async {
    const oldMedia = ExerciseMedia(type: MediaType.image, path: 'old');
    final repository = await _openExercisesTab(tester, [
      const Exercise(id: 'u1', name: 'Meu', activation: 'Core', media: oldMedia),
    ]);
    await tester.tap(find.text('Meu'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Editar exercício'));
    await tester.pumpAndSettle();

    final newMedia = _media.newMedia();
    _media.nextResult = newMedia;
    await _tapText(tester, 'Trocar');
    await _tapText(tester, 'Foto da galeria');
    await _tapText(tester, 'Salvar alterações');

    expect(repository.byId('u1')!.media, newMedia);
    expect(_media.discarded, [oldMedia]);
  });

  testWidgets('remove a mídia de um exercício do catálogo', (tester) async {
    final repository = await _openExercisesTab(tester);
    await tester.tap(find.text('Supino reto'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Editar exercício'));
    await tester.pumpAndSettle();

    await _tapText(tester, 'Remover');
    await _tapText(tester, 'Salvar alterações');

    expect(repository.byId('p1')!.media, isNull);
    // GIF do catálogo é asset: não há arquivo para apagar.
    expect(_media.discarded, isEmpty);
  });

  testWidgets('não aceita nome já cadastrado', (tester) async {
    await _openExercisesTab(tester);
    await _openNewExerciseForm(tester);

    await _fill(tester, 'Nome', 'supino reto');
    await _tapText(tester, 'Criar exercício');
    expect(find.text('Já existe um exercício com este nome.'), findsOneWidget);
  });

  testWidgets('edita e exclui um exercício pelo detalhe', (tester) async {
    const userMedia = ExerciseMedia(type: MediaType.gif, path: 'mine');
    final repository = await _openExercisesTab(tester, [
      _curl,
      const Exercise(id: 'u1', name: 'Meu', activation: 'Core', media: userMedia),
    ]);

    await tester.tap(find.text('Rosca direta'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Editar exercício'));
    await tester.pumpAndSettle();
    await _fill(tester, 'Nome', 'Rosca alternada');
    await _tapText(tester, 'Salvar alterações');
    expect(repository.byId('p2')!.name, 'Rosca alternada');
    // O detalhe acompanha a edição.
    expect(find.widgetWithText(AppBar, 'Rosca alternada'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Meu'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Editar exercício'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Excluir exercício'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();

    expect(repository.byId('u1'), isNull);
    expect(_media.discarded, [userMedia]);
    // Fecha o formulário e o detalhe, voltando para a lista.
    expect(find.text('Exercícios'), findsWidgets);
    expect(find.text('Meu'), findsNothing);
  });
}
