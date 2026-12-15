import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:video_player/video_player.dart';

import '../domain/exercise_media.dart';
import 'media_limits.dart';
import 'media_processor.dart';
import 'media_storage.dart';

/// De onde vem a mídia escolhida pelo usuário.
enum MediaOrigin {
  cameraPhoto,
  galleryPhoto,
  galleryGif,
  cameraVideo,
  galleryVideo,
}

/// Escolhe, otimiza e guarda a mídia da execução de um exercício.
abstract class ExerciseMediaService {
  /// Câmera disponível (celular); no desktop só há a galeria.
  bool get canUseCamera;

  /// Devolve a mídia já salva no aparelho, ou `null` se o usuário cancelou.
  /// Lança [MediaRejectedException] se a mídia passar dos [MediaLimits].
  Future<ExerciseMedia?> pick(MediaOrigin origin);

  /// Apaga o arquivo de uma mídia do usuário que deixou de ser usada.
  Future<void> discard(ExerciseMedia media);
}

class DeviceMediaService implements ExerciseMediaService {
  DeviceMediaService(this.storage, {ImagePicker? picker})
      : _picker = picker ?? ImagePicker();

  final MediaStorage storage;
  final ImagePicker _picker;

  @override
  bool get canUseCamera =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  Future<ExerciseMedia?> pick(MediaOrigin origin) {
    return switch (origin) {
      MediaOrigin.cameraPhoto => _pickPhoto(ImageSource.camera),
      MediaOrigin.galleryPhoto => _pickPhoto(ImageSource.gallery),
      MediaOrigin.galleryGif => _pickGif(),
      MediaOrigin.cameraVideo => _pickVideo(ImageSource.camera),
      MediaOrigin.galleryVideo => _pickVideo(ImageSource.gallery),
    };
  }

  @override
  Future<void> discard(ExerciseMedia media) async {
    if (media.isUserFile) await storage.delete(media.path);
  }

  Future<ExerciseMedia?> _pickPhoto(ImageSource source) async {
    // O plugin já reduz a foto no lado nativo (lida com HEIC e EXIF);
    // a compressão em Dart garante o limite em toda plataforma.
    final file = await _picker.pickImage(
      source: source,
      maxWidth: MediaLimits.photoMaxSide.toDouble(),
      maxHeight: MediaLimits.photoMaxSide.toDouble(),
      imageQuality: MediaLimits.photoJpegQuality,
      requestFullMetadata: false,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    if (isGif(bytes)) return _saveGif(bytes);
    final photo = await Isolate.run(() => compressPhoto(bytes));
    final path = await storage.saveBytes(photo, 'jpg');
    return ExerciseMedia(type: MediaType.image, path: path);
  }

  Future<ExerciseMedia?> _pickGif() async {
    // Sem maxWidth/imageQuality: no Android o redimensionamento nativo
    // transforma o GIF numa imagem parada.
    final file =
        await _picker.pickImage(source: ImageSource.gallery, requestFullMetadata: false);
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    if (!isGif(bytes)) {
      throw const MediaRejectedException(
          'O arquivo escolhido não é um GIF. Use "Foto da galeria".');
    }
    return _saveGif(bytes);
  }

  Future<ExerciseMedia> _saveGif(Uint8List bytes) async {
    final gif = await Isolate.run(() => compressGif(bytes));
    final path = await storage.saveBytes(gif, 'gif');
    return ExerciseMedia(type: MediaType.gif, path: path);
  }

  Future<ExerciseMedia?> _pickVideo(ImageSource source) async {
    final file = await _picker.pickVideo(
      source: source,
      maxDuration: MediaLimits.videoMaxDuration,
    );
    if (file == null) return null;

    final size = await file.length();
    if (size > MediaLimits.videoMaxBytes) {
      throw MediaRejectedException(
          'O vídeo tem ${formatBytes(size)}. O limite é '
          '${formatBytes(MediaLimits.videoMaxBytes)}: grave um trecho menor.');
    }
    final duration = await _videoDuration(file.path);
    // Meio segundo de tolerância para o arredondamento da gravação.
    if (duration >
        MediaLimits.videoMaxDuration + const Duration(milliseconds: 500)) {
      throw MediaRejectedException(
          'O vídeo tem ${duration.inSeconds} s. O limite é '
          '${MediaLimits.videoMaxDuration.inSeconds} s.');
    }

    final extension = p.extension(file.path).replaceFirst('.', '');
    final path =
        await storage.copyFile(file.path, extension.isEmpty ? 'mp4' : extension);
    return ExerciseMedia(type: MediaType.video, path: path);
  }

  Future<Duration> _videoDuration(String path) async {
    final controller = VideoPlayerController.file(File(path));
    try {
      await controller.initialize();
      return controller.value.duration;
    } catch (_) {
      throw const MediaRejectedException('Não foi possível ler o vídeo.');
    } finally {
      await controller.dispose();
    }
  }
}
