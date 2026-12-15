import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../domain/exercise.dart';
import '../../domain/exercise_media.dart';
import '../../domain/muscle_group.dart';
import '../../domain/workout.dart';
import '../../domain/workout_session.dart';

part 'app_database.g.dart';

/// Exercícios do usuário e alterações no catálogo.
///
/// O catálogo (1.324 exercícios) vem dos assets e não é copiado: aqui ficam
/// só os exercícios criados pelo usuário e os do catálogo que ele editou
/// (linha com [isBuiltIn]) ou excluiu ([removed], sem os demais dados).
@DataClassName('ExerciseRow')
class ExerciseRecords extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get activation => text()();
  TextColumn get description => text().withDefault(const Constant(''))();

  /// Nomes de [MuscleGroup] separados por vírgula.
  TextColumn get muscles => text().withDefault(const Constant(''))();

  /// Nome de [MediaType]; nulo quando não há mídia.
  TextColumn get mediaType => text().nullable()();

  /// Caminho da mídia: relativo à pasta de mídia do app quando
  /// [mediaLocation] é `app` (o caminho absoluto dessa pasta pode mudar,
  /// por exemplo numa atualização do app no iOS).
  TextColumn get mediaPath => text().nullable()();

  /// `asset`, `app` ou `absolute`.
  TextColumn get mediaLocation => text().nullable()();
  TextColumn get thumbnailAsset => text().nullable()();
  BoolColumn get isBuiltIn => boolean().withDefault(const Constant(false))();

  /// Exercício do catálogo excluído pelo usuário.
  BoolColumn get removed => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('WorkoutRow')
class WorkoutRecords extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();

  /// Ordem de criação (a lista de treinos mostra nessa ordem).
  IntColumn get sortOrder => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Exercícios de cada treino, na ordem.
@DataClassName('WorkoutExerciseRow')
class WorkoutExerciseRecords extends Table {
  TextColumn get workoutId =>
      text().references(WorkoutRecords, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();

  /// Sem chave estrangeira: exercícios do catálogo não estão no banco.
  TextColumn get exerciseId => text()();

  @override
  Set<Column<Object>> get primaryKey => {workoutId, position};
}

@DataClassName('SessionRow')
class SessionRecords extends Table {
  TextColumn get id => text()();

  /// Sem chave estrangeira: a sessão continua no histórico mesmo se o
  /// treino for excluído (o título fica copiado em [workoutTitle]).
  TextColumn get workoutId => text()();
  TextColumn get workoutTitle => text()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get finishedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('SessionSetRow')
class SessionSetRecords extends Table {
  TextColumn get sessionId =>
      text().references(SessionRecords, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get exerciseId => text()();
  RealColumn get load => real()();
  IntColumn get reps => integer()();

  @override
  Set<Column<Object>> get primaryKey => {sessionId, position};
}

/// Banco local do app (SQLite via Drift): tudo o que o usuário cria fica
/// salvo no aparelho (Q29: só no aparelho, sem conta nem sincronização).
@DriftDatabase(
  tables: [
    ExerciseRecords,
    WorkoutRecords,
    WorkoutExerciseRecords,
    SessionRecords,
    SessionSetRecords,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// [mediaDirectory] é a pasta de mídia do app, para guardar os caminhos
  /// das mídias do usuário de forma relativa.
  AppDatabase(super.executor, {this.mediaDirectory});

  /// Abre (ou cria) o banco na pasta de suporte do app.
  factory AppDatabase.open({String? mediaDirectory}) => AppDatabase(
    driftDatabase(
      name: 'pesa_peso',
      native: const DriftNativeOptions(
        databaseDirectory: getApplicationSupportDirectory,
      ),
    ),
    mediaDirectory: mediaDirectory,
  );

  final String? mediaDirectory;

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  // ---------------------------------------------------------------------
  // Exercícios

  /// Biblioteca completa: o [catalog] com as alterações do usuário
  /// aplicadas, mais os exercícios criados por ele.
  Future<List<Exercise>> loadExercises(List<Exercise> catalog) async {
    final byId = {for (final e in catalog) e.id: e};
    final created = <Exercise>[];
    for (final row in await select(exerciseRecords).get()) {
      if (row.removed) {
        byId.remove(row.id);
      } else if (row.isBuiltIn) {
        byId[row.id] = _exerciseFromRow(row);
      } else {
        created.add(_exerciseFromRow(row));
      }
    }
    return [...byId.values, ...created];
  }

  /// Salva um exercício criado ou editado.
  Future<void> saveExercise(Exercise exercise) =>
      into(exerciseRecords).insertOnConflictUpdate(_exerciseToRow(exercise));

  /// Exclui um exercício. Os do catálogo ficam marcados como excluídos,
  /// para não voltarem na próxima abertura.
  Future<void> deleteExercise(Exercise exercise) async {
    if (!exercise.isBuiltIn) {
      await (delete(
        exerciseRecords,
      )..where((r) => r.id.equals(exercise.id))).go();
      return;
    }
    await into(exerciseRecords).insertOnConflictUpdate(
      ExerciseRecordsCompanion.insert(
        id: exercise.id,
        name: exercise.name,
        activation: exercise.activation,
        isBuiltIn: const Value(true),
        removed: const Value(true),
        // Limpa dados de uma edição anterior.
        description: const Value(''),
        muscles: const Value(''),
        mediaType: const Value(null),
        mediaPath: const Value(null),
        mediaLocation: const Value(null),
        thumbnailAsset: const Value(null),
      ),
    );
  }

  Exercise _exerciseFromRow(ExerciseRow row) => Exercise(
    id: row.id,
    name: row.name,
    activation: row.activation,
    description: row.description,
    muscles: Set.unmodifiable({
      for (final name in row.muscles.split(','))
        if (name.isNotEmpty) ?MuscleGroup.byName(name),
    }),
    media: _mediaFromRow(row),
    thumbnailAsset: row.thumbnailAsset,
    isBuiltIn: row.isBuiltIn,
  );

  ExerciseRecordsCompanion _exerciseToRow(Exercise e) {
    final media = e.media;
    final (location, path) = media == null ? (null, null) : _storedPath(media);
    return ExerciseRecordsCompanion.insert(
      id: e.id,
      name: e.name,
      activation: e.activation,
      description: Value(e.description),
      muscles: Value(
        MuscleGroup.sorted(e.muscles).map((m) => m.name).join(','),
      ),
      mediaType: Value(media?.type.name),
      mediaPath: Value(path),
      mediaLocation: Value(location),
      thumbnailAsset: Value(e.thumbnailAsset),
      isBuiltIn: Value(e.isBuiltIn),
      removed: const Value(false),
    );
  }

  (String, String) _storedPath(ExerciseMedia media) {
    if (media.isAsset) return ('asset', media.path);
    final dir = mediaDirectory;
    if (dir != null && p.isWithin(dir, media.path)) {
      return ('app', p.relative(media.path, from: dir));
    }
    return ('absolute', media.path);
  }

  ExerciseMedia? _mediaFromRow(ExerciseRow row) {
    final path = row.mediaPath;
    final type = MediaType.values.asNameMap()[row.mediaType];
    if (path == null || type == null) return null;
    return switch (row.mediaLocation) {
      'asset' => ExerciseMedia(type: type, path: path, isAsset: true),
      'app' => ExerciseMedia(
        type: type,
        path: mediaDirectory == null ? path : p.join(mediaDirectory!, path),
      ),
      _ => ExerciseMedia(type: type, path: path),
    };
  }

  // ---------------------------------------------------------------------
  // Treinos

  Future<List<Workout>> loadWorkouts() async {
    final workouts = await (select(
      workoutRecords,
    )..orderBy([(w) => OrderingTerm.asc(w.sortOrder)])).get();
    final items = await (select(
      workoutExerciseRecords,
    )..orderBy([(i) => OrderingTerm.asc(i.position)])).get();
    final idsByWorkout = <String, List<String>>{};
    for (final item in items) {
      idsByWorkout.putIfAbsent(item.workoutId, () => []).add(item.exerciseId);
    }
    return [
      for (final w in workouts)
        Workout(
          id: w.id,
          title: w.title,
          exerciseIds: List.unmodifiable(idsByWorkout[w.id] ?? const []),
        ),
    ];
  }

  /// Salva um treino novo (no fim da lista) ou editado (mesma posição).
  Future<void> saveWorkout(Workout workout) => transaction(() async {
    final existing = await (select(
      workoutRecords,
    )..where((w) => w.id.equals(workout.id))).getSingleOrNull();
    final sortOrder = existing?.sortOrder ?? await _nextWorkoutOrder();
    await into(workoutRecords).insertOnConflictUpdate(
      WorkoutRecordsCompanion.insert(
        id: workout.id,
        title: workout.title,
        sortOrder: sortOrder,
      ),
    );
    await (delete(
      workoutExerciseRecords,
    )..where((i) => i.workoutId.equals(workout.id))).go();
    await batch(
      (b) => b.insertAll(workoutExerciseRecords, [
        for (final (i, id) in workout.exerciseIds.indexed)
          WorkoutExerciseRecordsCompanion.insert(
            workoutId: workout.id,
            position: i,
            exerciseId: id,
          ),
      ]),
    );
  });

  Future<int> _nextWorkoutOrder() async {
    final max = workoutRecords.sortOrder.max();
    final row = await (selectOnly(
      workoutRecords,
    )..addColumns([max])).getSingle();
    return (row.read(max) ?? -1) + 1;
  }

  /// Exclui o treino; as sessões feitas com ele continuam no histórico.
  Future<void> deleteWorkout(String id) =>
      (delete(workoutRecords)..where((w) => w.id.equals(id))).go();

  // ---------------------------------------------------------------------
  // Sessões (histórico)

  Future<List<WorkoutSession>> loadSessions() async {
    final sessions = await (select(
      sessionRecords,
    )..orderBy([(s) => OrderingTerm.asc(s.startedAt)])).get();
    final sets = await (select(
      sessionSetRecords,
    )..orderBy([(s) => OrderingTerm.asc(s.position)])).get();
    final setsBySession = <String, List<SessionSet>>{};
    for (final s in sets) {
      setsBySession
          .putIfAbsent(s.sessionId, () => [])
          .add(
            SessionSet(exerciseId: s.exerciseId, load: s.load, reps: s.reps),
          );
    }
    return [
      for (final s in sessions)
        WorkoutSession(
          id: s.id,
          workoutId: s.workoutId,
          workoutTitle: s.workoutTitle,
          startedAt: s.startedAt,
          finishedAt: s.finishedAt,
          sets: List.unmodifiable(setsBySession[s.id] ?? const []),
        ),
    ];
  }

  Future<void> saveSession(WorkoutSession session) => transaction(() async {
    await into(sessionRecords).insertOnConflictUpdate(
      SessionRecordsCompanion.insert(
        id: session.id,
        workoutId: session.workoutId,
        workoutTitle: session.workoutTitle,
        startedAt: session.startedAt,
        finishedAt: session.finishedAt,
      ),
    );
    await (delete(
      sessionSetRecords,
    )..where((s) => s.sessionId.equals(session.id))).go();
    await batch(
      (b) => b.insertAll(sessionSetRecords, [
        for (final (i, set) in session.sets.indexed)
          SessionSetRecordsCompanion.insert(
            sessionId: session.id,
            position: i,
            exerciseId: set.exerciseId,
            load: set.load,
            reps: set.reps,
          ),
      ]),
    );
  });
}
