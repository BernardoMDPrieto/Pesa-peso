import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'package:pesa_peso/data/database/app_database.dart';
import 'package:pesa_peso/data/database/write_queue.dart';
import 'package:pesa_peso/data/exercises_repository.dart';
import 'package:pesa_peso/data/sessions_repository.dart';
import 'package:pesa_peso/data/workouts_repository.dart';
import 'package:pesa_peso/domain/exercise.dart';
import 'package:pesa_peso/domain/exercise_media.dart';
import 'package:pesa_peso/domain/muscle_group.dart';
import 'package:pesa_peso/domain/workout_session.dart';

/// Catálogo pequeno no lugar dos 1.324 exercícios do app.
const _catalog = [
  Exercise(
    id: 'ds0001',
    name: 'Bench press',
    activation: 'Pectorals',
    muscles: {MuscleGroup.chest},
    media: ExerciseMedia(
      type: MediaType.gif,
      path: 'assets/exercises/gifs/0001.gif',
      isAsset: true,
    ),
    thumbnailAsset: 'assets/exercises/thumbs/0001.jpg',
    isBuiltIn: true,
  ),
  Exercise(
    id: 'ds0002',
    name: 'Squat',
    activation: 'Quads',
    muscles: {MuscleGroup.quads},
    isBuiltIn: true,
  ),
];

late Directory _temp;
late String _mediaDir;

/// Abre o banco num arquivo, como o app faz no aparelho.
AppDatabase _openFile() => AppDatabase(
  NativeDatabase(File(p.join(_temp.path, 'pesa_peso.sqlite'))),
  mediaDirectory: _mediaDir,
);

/// Fecha e reabre o banco: equivale a fechar e abrir o app.
Future<AppDatabase> _restart(AppDatabase db) async {
  await db.close();
  return _openFile();
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  setUp(() {
    _temp = Directory.systemTemp.createTempSync('pesa_peso_db_test');
    _mediaDir = p.join(_temp.path, 'exercise_media');
  });
  tearDown(() => _temp.deleteSync(recursive: true));

  test('exercício criado continua lá depois de reabrir o app', () async {
    var db = _openFile();
    final repo = ExercisesRepository(await db.loadExercises(_catalog), db);
    final photo = p.join(_mediaDir, '123-0.jpg');
    final created = repo.add(
      name: 'Supino com pausa',
      activation: 'Peitoral',
      description: 'Pausa de 2 s no peito.',
      muscles: {MuscleGroup.chest, MuscleGroup.triceps},
      media: ExerciseMedia(type: MediaType.image, path: photo),
    );
    await repo.flush();

    db = await _restart(db);
    final loaded = await db.loadExercises(_catalog);
    final again = loaded.singleWhere((e) => e.id == created.id);
    expect(again.name, 'Supino com pausa');
    expect(again.description, 'Pausa de 2 s no peito.');
    expect(again.muscles, {MuscleGroup.chest, MuscleGroup.triceps});
    expect(again.media, ExerciseMedia(type: MediaType.image, path: photo));
    expect(again.isBuiltIn, isFalse);
    expect(loaded, hasLength(3)); // catálogo + o criado

    // O caminho da mídia fica relativo à pasta do app.
    final row = await db.select(db.exerciseRecords).getSingle();
    expect(row.mediaPath, '123-0.jpg');
    expect(row.mediaLocation, 'app');
    await db.close();
  });

  test('edições e exclusões no catálogo são mantidas', () async {
    var db = _openFile();
    final repo = ExercisesRepository(await db.loadExercises(_catalog), db);
    repo.update(
      repo
          .byId('ds0001')!
          .copyWith(
            name: 'Supino reto',
            muscles: {MuscleGroup.chest, MuscleGroup.shoulders},
          ),
    );
    repo.remove('ds0002');
    final mine = repo.add(name: 'Prancha', activation: 'Abdômen');
    repo.remove(mine.id);
    await repo.flush();

    db = await _restart(db);
    final loaded = await db.loadExercises(_catalog);
    expect(loaded.map((e) => e.id), ['ds0001']);
    final bench = loaded.single;
    expect(bench.name, 'Supino reto');
    expect(bench.muscles, {MuscleGroup.chest, MuscleGroup.shoulders});
    // A mídia do catálogo (asset) e a miniatura continuam.
    expect(bench.media, _catalog.first.media);
    expect(bench.thumbnailAsset, 'assets/exercises/thumbs/0001.jpg');
    expect(bench.isBuiltIn, isTrue);
    await db.close();
  });

  test('treinos mantêm ordem, exercícios e edições', () async {
    var db = _openFile();
    final repo = WorkoutsRepository(await db.loadWorkouts(), db);
    final a = repo.create(title: 'Treino A', exerciseIds: ['e2', 'e1']);
    final b = repo.create(title: 'Treino B', exerciseIds: ['e3']);
    repo.update(
      a.copyWith(title: 'Treino A1', exerciseIds: ['e1', 'e2', 'e4']),
    );
    repo.remove(b.id);
    repo.create(title: 'Treino C', exerciseIds: ['e5']);
    await repo.flush();

    db = await _restart(db);
    final loaded = await db.loadWorkouts();
    expect(loaded.map((w) => w.title), ['Treino A1', 'Treino C']);
    expect(loaded.first.exerciseIds, ['e1', 'e2', 'e4']);
    expect(loaded.last.exerciseIds, ['e5']);
    await db.close();
  });

  test(
    'histórico de treinos é salvo e sobrevive à exclusão do treino',
    () async {
      var db = _openFile();
      final workouts = WorkoutsRepository(await db.loadWorkouts(), db);
      final sessions = SessionsRepository(await db.loadSessions(), db);
      final workout = workouts.create(title: 'Treino A', exerciseIds: ['e1']);
      sessions.save(
        workoutId: workout.id,
        workoutTitle: workout.title,
        startedAt: DateTime(2026, 12, 14, 18),
        finishedAt: DateTime(2026, 12, 14, 18, 52, 30),
        sets: const [
          SessionSet(exerciseId: 'e1', load: 20, reps: 10),
          SessionSet(exerciseId: 'e1', load: 22.5, reps: 8),
          SessionSet(exerciseId: 'e2', load: 0, reps: 12),
        ],
      );
      workouts.remove(workout.id);
      await workouts.flush();
      await sessions.flush();

      db = await _restart(db);
      expect(await db.loadWorkouts(), isEmpty);
      final session = (await db.loadSessions()).single;
      expect(session.workoutTitle, 'Treino A');
      expect(session.startedAt, DateTime(2026, 12, 14, 18));
      expect(session.duration, const Duration(minutes: 52, seconds: 30));
      expect(
        [for (final s in session.sets) '${s.exerciseId} ${s.load}x${s.reps}'],
        ['e1 20.0x10', 'e1 22.5x8', 'e2 0.0x12'],
      );

      // A sugestão da última sessão também volta depois de reabrir.
      final reopened = SessionsRepository(await db.loadSessions(), db);
      expect(reopened.lastSetsOf('e1').map((s) => s.load), [20, 22.5]);
      await db.close();
    },
  );

  test('uma gravação com erro não impede as próximas', () async {
    final queue = WriteQueue();
    final done = <String>[];
    final errors = <FlutterErrorDetails>[];
    final previous = FlutterError.onError;
    FlutterError.onError = errors.add;
    addTearDown(() => FlutterError.onError = previous);

    queue.add('a', () async => done.add('a'));
    queue.add('b', () async => throw StateError('disco cheio'));
    queue.add('c', () async => done.add('c'));
    await queue.flush();

    expect(done, ['a', 'c']);
    expect(errors.single.exception, isA<StateError>());
  });
}
