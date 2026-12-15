import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'media_limits.dart';

// Funções puras e síncronas: chame-as num isolate (`Isolate.run`), porque
// decodificar e recodificar imagens trava a interface.

/// `true` se os bytes começam com a assinatura de um GIF.
bool isGif(Uint8List bytes) =>
    bytes.length >= 6 &&
    bytes[0] == 0x47 && // G
    bytes[1] == 0x49 && // I
    bytes[2] == 0x46 && // F
    bytes[3] == 0x38; // 8

/// Foto → JPEG com no máximo [MediaLimits.photoMaxSide] px no maior lado.
///
/// Aplica a rotação do EXIF, porque o JPEG gerado não guarda metadados.
Uint8List compressPhoto(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) {
    throw const MediaRejectedException('Formato de imagem não suportado.');
  }
  var photo = img.bakeOrientation(decoded);
  photo = _fitWithin(photo, MediaLimits.photoMaxSide);
  final output = img.encodeJpg(photo, quality: MediaLimits.photoJpegQuality);
  if (output.length > MediaLimits.photoMaxBytes) {
    throw MediaRejectedException(
        'A foto ficou com ${formatBytes(output.length)} mesmo reduzida. '
        'O limite é ${formatBytes(MediaLimits.photoMaxBytes)}.');
  }
  return output;
}

/// GIF → GIF com no máximo [MediaLimits.gifMaxSide] px e
/// [MediaLimits.gifMaxFrames] quadros, mantendo a duração da animação.
Uint8List compressGif(Uint8List bytes) {
  if (bytes.length > MediaLimits.gifMaxInputBytes) {
    throw MediaRejectedException(
        'O GIF tem ${formatBytes(bytes.length)}. '
        'Escolha um de até ${formatBytes(MediaLimits.gifMaxInputBytes)}.');
  }
  final decoder = img.GifDecoder();
  final info = decoder.startDecode(bytes);
  if (info == null) {
    throw const MediaRejectedException('O arquivo não é um GIF válido.');
  }
  final frameCount = math.max(1, decoder.numFrames());
  if (info.width * info.height * 4 * frameCount >
      MediaLimits.gifMaxDecodedBytes) {
    throw const MediaRejectedException(
        'O GIF tem resolução ou quadros demais. Escolha um GIF menor.');
  }
  final decoded = decoder.decode(bytes);
  if (decoded == null) {
    throw const MediaRejectedException('Não foi possível ler o GIF.');
  }

  var animation = _limitFrames(decoded, MediaLimits.gifMaxFrames);
  animation = _fitWithin(animation, MediaLimits.gifMaxSide);
  final output = img.encodeGif(animation);
  if (output.length > MediaLimits.gifMaxBytes) {
    throw MediaRejectedException(
        'Mesmo otimizado, o GIF ficou com ${formatBytes(output.length)}. '
        'O limite é ${formatBytes(MediaLimits.gifMaxBytes)}: '
        'use um GIF mais curto.');
  }
  return output;
}

/// Reduz a imagem (todos os quadros) para caber em [maxSide], sem ampliar.
img.Image _fitWithin(img.Image image, int maxSide) {
  if (image.width <= maxSide && image.height <= maxSide) return image;
  final landscape = image.width >= image.height;
  return img.copyResize(
    image,
    width: landscape ? maxSide : null,
    height: landscape ? null : maxSide,
    interpolation: img.Interpolation.average,
  );
}

/// Mantém 1 a cada N quadros, somando a duração dos quadros pulados.
img.Image _limitFrames(img.Image animation, int maxFrames) {
  final frames = animation.frames;
  if (frames.length <= maxFrames) return animation;
  final step = (frames.length / maxFrames).ceil();

  img.Image? result;
  for (var start = 0; start < frames.length; start += step) {
    final end = math.min(start + step, frames.length);
    var duration = 0;
    for (var i = start; i < end; i++) {
      duration += frames[i].frameDuration;
    }
    final frame = frames[start].clone(noAnimation: true)
      ..frameDuration = duration;
    if (result == null) {
      result = frame
        ..loopCount = animation.loopCount
        ..frameType = animation.frameType;
    } else {
      result.addFrame(frame);
    }
  }
  return result!;
}
