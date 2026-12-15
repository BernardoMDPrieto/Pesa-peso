import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Pasta do app onde ficam as mídias enviadas pelo usuário.
///
/// Toda mídia do usuário passa por aqui: assim é possível apagar arquivos
/// que nenhum exercício usa mais e não lotar a memória do aparelho.
class MediaStorage {
  MediaStorage(this.directory);

  final Directory directory;
  int _sequence = 0;

  static Future<MediaStorage> open() async {
    final base = await getApplicationSupportDirectory();
    final directory = Directory(p.join(base.path, 'exercise_media'));
    await directory.create(recursive: true);
    return MediaStorage(directory);
  }

  Future<String> saveBytes(Uint8List bytes, String extension) async {
    final file = File(_newPath(extension));
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  Future<String> copyFile(String sourcePath, String extension) async {
    final copy = await File(sourcePath).copy(_newPath(extension));
    return copy.path;
  }

  /// `true` se o arquivo está na pasta de mídia do app.
  bool owns(String path) => p.isWithin(directory.path, path);

  /// Apaga o arquivo, se for da pasta de mídia do app.
  Future<void> delete(String path) async {
    if (!owns(path)) return;
    try {
      await File(path).delete();
    } on FileSystemException {
      // Já não existe: nada a fazer.
    }
  }

  /// Apaga os arquivos que não estão em [referenced].
  Future<void> deleteUnreferenced(Set<String> referenced) async {
    if (!await directory.exists()) return;
    final keep = referenced.map(p.normalize).toSet();
    await for (final entity in directory.list()) {
      if (entity is File && !keep.contains(p.normalize(entity.path))) {
        await delete(entity.path);
      }
    }
  }

  String _newPath(String extension) => p.join(directory.path,
      '${DateTime.now().microsecondsSinceEpoch}-${_sequence++}.$extension');
}
