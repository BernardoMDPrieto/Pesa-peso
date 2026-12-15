import 'package:flutter/foundation.dart';

import '../domain/exercise.dart';
import '../domain/exercise_media.dart';
import '../domain/muscle_group.dart';
import 'database/app_database.dart';
import 'database/write_queue.dart';

/// Biblioteca de exercícios: começa com o catálogo e pode ser customizada
/// (criar, editar e excluir).
///
/// Mantém a lista em memória (as telas leem na hora) e, com [database],
/// grava cada mudança no banco do aparelho. Sem banco (testes), fica só em
/// memória.
class ExercisesRepository extends ChangeNotifier {
  ExercisesRepository([List<Exercise> initial = const [], this.database])
    : _exercises = List.of(initial);

  final AppDatabase? database;
  final _writes = WriteQueue();
  final List<Exercise> _exercises;
  int _sequence = 0;

  /// Completa quando as mudanças já foram gravadas no banco.
  Future<void> flush() => _writes.flush();

  void _persist(String description, Future<void> Function(AppDatabase) write) {
    final db = database;
    if (db != null) _writes.add(description, () => write(db));
  }

  // O catálogo tem mais de mil itens: ordenação e chaves de busca ficam em
  // cache e são refeitas só quando a lista muda.
  List<Exercise>? _sortedCache;
  final Map<String, String> _searchKeys = {};

  /// Todos os exercícios, em ordem alfabética.
  List<Exercise> get all {
    return _sortedCache ??= List.unmodifiable(
      List.of(_exercises)..sort((a, b) => _sortKey(a).compareTo(_sortKey(b))),
    );
  }

  /// Caminhos dos arquivos de mídia do usuário em uso pela biblioteca.
  Set<String> get userMediaPaths => {
    for (final e in _exercises)
      if (e.media case final media? when media.isUserFile) media.path,
  };

  Exercise? byId(String id) {
    for (final exercise in _exercises) {
      if (exercise.id == id) return exercise;
    }
    return null;
  }

  /// Pesquisa por nome ou ativação, sem diferenciar maiúsculas nem acentos.
  /// Todos os termos digitados precisam aparecer.
  List<Exercise> search(String query) {
    final terms = normalize(query)
        .split(' ')
        .where((t) => t.isNotEmpty)
        .toList();
    if (terms.isEmpty) return all;
    return all.where((exercise) {
      final haystack = _searchKey(exercise);
      return terms.every(haystack.contains);
    }).toList();
  }

  /// `true` se já existe outro exercício com este nome.
  bool isNameTaken(String name, {String? exceptId}) {
    final normalized = normalize(name);
    return _exercises.any(
      (e) => e.id != exceptId && normalize(e.name) == normalized,
    );
  }

  Exercise add({
    required String name,
    required String activation,
    String description = '',
    Set<MuscleGroup> muscles = const {},
    ExerciseMedia? media,
  }) {
    final created = Exercise(
      id: 'u${DateTime.now().microsecondsSinceEpoch}-${_sequence++}',
      name: name.trim(),
      activation: activation.trim(),
      description: description.trim(),
      muscles: Set.unmodifiable(muscles),
      media: media,
    );
    _exercises.add(created);
    _changed();
    _persist('o exercício', (db) => db.saveExercise(created));
    return created;
  }

  void update(Exercise exercise) {
    final index = _exercises.indexWhere((e) => e.id == exercise.id);
    if (index < 0) return;
    _exercises[index] = exercise;
    _searchKeys.remove(exercise.id);
    _changed();
    _persist('o exercício', (db) => db.saveExercise(exercise));
  }

  // Q5 ainda em aberto: a exclusão remove só da biblioteca. Os treinos
  // deixam de mostrar o exercício e o histórico mostra "Exercício excluído".
  /// Remove o exercício e o devolve, para quem chamou apagar a mídia.
  Exercise? remove(String id) {
    final index = _exercises.indexWhere((e) => e.id == id);
    if (index < 0) return null;
    final removed = _exercises.removeAt(index);
    _searchKeys.remove(id);
    _changed();
    _persist('a exclusão do exercício', (db) => db.deleteExercise(removed));
    return removed;
  }

  void _changed() {
    _sortedCache = null;
    notifyListeners();
  }

  String _searchKey(Exercise e) =>
      _searchKeys[e.id] ??= normalize('${e.name} ${e.activation}');

  String _sortKey(Exercise e) => _searchKey(e);
}

const _accented = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
const _unaccented = 'aaaaaeeeeiiiiooooouuuucn';

/// Minúsculas, sem acentos e com espaços simples: usado na busca.
String normalize(String text) {
  final buffer = StringBuffer();
  for (final char in text.toLowerCase().trim().split('')) {
    final index = _accented.indexOf(char);
    buffer.write(index >= 0 ? _unaccented[index] : char);
  }
  return buffer.toString().replaceAll(RegExp(r'\s+'), ' ');
}
