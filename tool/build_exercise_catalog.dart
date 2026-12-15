// Gera o catálogo de exercícios do app a partir do exercises-dataset.
//
// Uso (na raiz do projeto):
//   dart run tool/build_exercise_catalog.dart exercises-dataset-main
//
// Saída:
//   assets/exercises/catalog.json  nome, ativação, descrição (inglês), mídia
//                                  e grupos musculares do mapa do corpo
//   assets/exercises/gifs/         GIFs 180×180 da execução
//   assets/exercises/thumbs/       miniaturas JPG 180×180 (lista)
//
// Mídia © Gym visual — https://gymvisual.com/ (ver NOTICE.md do dataset).
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:pesa_peso/domain/muscle_group.dart';

/// Músculos do dataset (alvo e secundários) → grupos do mapa do corpo.
/// Os que não aparecem no mapa (sistema cardiovascular, flexores do
/// quadril, serrátil, tornozelos, pés, mãos, canelas) ficam só no texto
/// de ativação.
const _datasetMuscles = <String, MuscleGroup>{
  'abs': MuscleGroup.abs,
  'abdominals': MuscleGroup.abs,
  'lower abs': MuscleGroup.abs,
  'core': MuscleGroup.abs,
  'obliques': MuscleGroup.obliques,
  'pectorals': MuscleGroup.chest,
  'chest': MuscleGroup.chest,
  'upper chest': MuscleGroup.chest,
  'delts': MuscleGroup.shoulders,
  'deltoids': MuscleGroup.shoulders,
  'rear deltoids': MuscleGroup.shoulders,
  'shoulders': MuscleGroup.shoulders,
  'rotator cuff': MuscleGroup.shoulders,
  'biceps': MuscleGroup.biceps,
  'brachialis': MuscleGroup.biceps,
  'triceps': MuscleGroup.triceps,
  'forearms': MuscleGroup.forearms,
  'wrists': MuscleGroup.forearms,
  'wrist flexors': MuscleGroup.forearms,
  'wrist extensors': MuscleGroup.forearms,
  'grip muscles': MuscleGroup.forearms,
  'traps': MuscleGroup.trapezius,
  'trapezius': MuscleGroup.trapezius,
  'levator scapulae': MuscleGroup.trapezius,
  'upper back': MuscleGroup.upperBack,
  'rhomboids': MuscleGroup.upperBack,
  'back': MuscleGroup.upperBack,
  'lats': MuscleGroup.lats,
  'latissimus dorsi': MuscleGroup.lats,
  'spine': MuscleGroup.lowerBack,
  'lower back': MuscleGroup.lowerBack,
  'glutes': MuscleGroup.glutes,
  'abductors': MuscleGroup.abductors,
  'adductors': MuscleGroup.adductors,
  'inner thighs': MuscleGroup.adductors,
  'groin': MuscleGroup.adductors,
  'quads': MuscleGroup.quads,
  'quadriceps': MuscleGroup.quads,
  'hamstrings': MuscleGroup.hamstrings,
  'calves': MuscleGroup.calves,
  'soleus': MuscleGroup.calves,
  'sternocleidomastoid': MuscleGroup.neck,
};

void main(List<String> args) {
  if (args.length != 1) {
    stderr.writeln('Uso: dart run tool/build_exercise_catalog.dart <pasta do dataset>');
    exit(64);
  }
  final datasetDir = args.single;
  final records = (jsonDecode(
          File(p.join(datasetDir, 'data', 'exercises.json')).readAsStringSync())
      as List)
      .cast<Map<String, dynamic>>();

  final outDir = Directory(p.join('assets', 'exercises'));
  final gifDir = Directory(p.join(outDir.path, 'gifs'));
  final thumbDir = Directory(p.join(outDir.path, 'thumbs'));
  for (final dir in [gifDir, thumbDir]) {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
    dir.createSync(recursive: true);
  }

  // O dataset traz a mídia em subpastas diferentes conforme a versão.
  final gifSources = [
    p.join(datasetDir, 'videos'),
    p.join(datasetDir, 'exercises-dataset-main', 'videos'),
  ];
  final thumbSources = [
    p.join(datasetDir, 'images'),
    p.join(datasetDir, 'exercises-dataset-main', 'images'),
  ];

  final usedNames = <String>{};
  final catalog = <Map<String, Object?>>[];
  var missingGifs = 0, missingThumbs = 0, withoutMuscles = 0;

  for (final record in records) {
    final id = record['id'] as String;
    var name = _capitalize((record['name'] as String).trim());
    // Nomes precisam ser únicos no app.
    if (!usedNames.add(name.toLowerCase())) {
      name = '$name ($id)';
      usedNames.add(name.toLowerCase());
    }

    final muscles = <String>[
      record['target'] as String,
      ...(record['secondary_muscles'] as List).cast<String>(),
    ];
    final activation = muscles
        .map((m) => m.trim())
        .where((m) => m.isNotEmpty)
        .fold<List<String>>([], (list, m) => list.contains(m) ? list : [...list, m])
        .join(', ');

    final groups = MuscleGroup.sorted({
      for (final m in muscles) ?_datasetMuscles[m.trim().toLowerCase()],
    });
    if (groups.isEmpty) withoutMuscles++;

    final gifName = p.basename(record['gif_url'] as String);
    final thumbName = p.basename(record['image'] as String);
    final hasGif = _copyFirst(gifSources, gifName, gifDir.path);
    final hasThumb = _copyFirst(thumbSources, thumbName, thumbDir.path);
    if (!hasGif) missingGifs++;
    if (!hasThumb) missingThumbs++;

    catalog.add({
      'id': 'ds$id',
      'name': name,
      'activation': _capitalize(activation),
      'description': ((record['instructions'] as Map)['en'] as String).trim(),
      'muscles': [for (final g in groups) g.name],
      if (hasGif) 'gif': gifName,
      if (hasThumb) 'thumb': thumbName,
    });
  }

  File(p.join(outDir.path, 'catalog.json'))
      .writeAsStringSync(jsonEncode(catalog));
  stdout.writeln('${catalog.length} exercícios; '
      'sem GIF: $missingGifs; sem miniatura: $missingThumbs; '
      'sem músculo no mapa: $withoutMuscles');
}

bool _copyFirst(List<String> sourceDirs, String fileName, String targetDir) {
  for (final dir in sourceDirs) {
    final file = File(p.join(dir, fileName));
    if (file.existsSync()) {
      file.copySync(p.join(targetDir, fileName));
      return true;
    }
  }
  return false;
}

String _capitalize(String text) =>
    text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
