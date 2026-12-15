import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app/theme.dart';
import 'data/exercise_catalog.dart';
import 'data/exercises_repository.dart';
import 'data/sessions_repository.dart';
import 'data/workouts_repository.dart';
import 'media/exercise_media_service.dart';
import 'media/media_storage.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final catalog = await ExerciseCatalog.load(rootBundle);
  final exercises = ExercisesRepository(catalog);
  final storage = await MediaStorage.open();
  // Os dados ainda ficam só em memória (Q29): mídias de execuções
  // anteriores não pertencem a nenhum exercício e são apagadas.
  await storage.deleteUnreferenced(exercises.userMediaPaths);

  runApp(PesaPesoApp(
    workouts: WorkoutsRepository(),
    exercises: exercises,
    sessions: SessionsRepository(),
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
