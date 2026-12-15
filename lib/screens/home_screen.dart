import 'package:material_ui/material_ui.dart';

import '../data/exercises_repository.dart';
import '../data/sessions_repository.dart';
import '../data/workouts_repository.dart';
import '../media/exercise_media_service.dart';
import 'calendar/calendar_screen.dart';
import 'exercises/exercises_screen.dart';
import 'workouts/workouts_screen.dart';

/// Tela inicial: barra inferior com Treinos, Exercícios e Calendário,
/// abrindo em Treinos (Q30).
class HomeScreen extends StatefulWidget {
  const HomeScreen({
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
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tabIndex,
        children: [
          WorkoutsScreen(
            workouts: widget.workouts,
            exercises: widget.exercises,
            sessions: widget.sessions,
            mediaService: widget.mediaService,
          ),
          ExercisesScreen(
            exercises: widget.exercises,
            sessions: widget.sessions,
            mediaService: widget.mediaService,
          ),
          CalendarScreen(
            sessions: widget.sessions,
            exercises: widget.exercises,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.list_alt_outlined),
            selectedIcon: Icon(Icons.list_alt),
            label: 'Treinos',
          ),
          NavigationDestination(
            icon: Icon(Icons.fitness_center_outlined),
            selectedIcon: Icon(Icons.fitness_center),
            label: 'Exercícios',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Calendário',
          ),
        ],
      ),
    );
  }
}
