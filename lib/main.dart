import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app/theme.dart';
import 'data/database/app_database.dart';
import 'data/exercise_catalog.dart';
import 'data/exercises_repository.dart';
import 'data/sessions_repository.dart';
import 'data/workouts_repository.dart';
import 'media/exercise_media_service.dart';
import 'media/media_storage.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await MediaStorage.open();
  // Q29: os dados ficam salvos só no aparelho (SQLite via Drift).
  final database = AppDatabase.open(mediaDirectory: storage.directory.path);
  final catalog = await ExerciseCatalog.load(rootBundle);
  final exercises =
      ExercisesRepository(await database.loadExercises(catalog), database);
  final workouts = WorkoutsRepository(await database.loadWorkouts(), database);
  final sessions = SessionsRepository(await database.loadSessions(), database);
  // Só depois de carregar o banco: apaga mídias que nenhum exercício usa
  // (ex.: escolhidas num formulário que não foi salvo).
  await storage.deleteUnreferenced(exercises.userMediaPaths);

  runApp(PesaPesoApp(
    workouts: workouts,
    exercises: exercises,
    sessions: sessions,
    mediaService: DeviceMediaService(storage),
  ));
}

class PesaPesoApp extends StatelessWidget {
  const PesaPesoApp({
    super.key,
    required this.workouts,
    required this.exercises,
    required this.sessions,
    required this.mediaService,
  });

  final WorkoutsRepository workouts;
  final ExercisesRepository exercises;
  final SessionsRepository sessions;
  final ExerciseMediaService mediaService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pesa Peso',
      debugShowCheckedModeBanner: false,
      // Q31: somente pt-BR, somente tema escuro.
      theme: darkTheme,
      themeMode: ThemeMode.dark,
      home: HomeScreen(
        workouts: workouts,
        exercises: exercises,
        sessions: sessions,
        mediaService: mediaService,
      ),
    );
  }
}
