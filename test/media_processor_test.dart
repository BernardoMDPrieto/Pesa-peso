import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

import 'package:pesa_peso/media/media_limits.dart';
import 'package:pesa_peso/media/media_processor.dart';
import 'package:pesa_peso/media/media_storage.dart';

/// GIF animado sintético com [frames] quadros de [width]×[height].
Uint8List _gif(int width, int height, int frames, {int frameMs = 50}) {
  img.Image? animation;
  for (var i = 0; i < frames; i++) {
    final frame = img.Image(width: width, height: height)
      ..frameDuration = frameMs;
    img.fill(frame, color: img.ColorRgb8((i * 37) % 256, 120, 200));
    img.fillRect(frame,
        x1: i % width, y1: 0, x2: (i % width) + 10, y2: height ~/ 2,
        color: img.ColorRgb8(255, 255, 255));
    if (animation == null) {
      animation = frame;
    } else {
      animation.addFrame(frame);
    }
  }
  return img.encodeGif(animation!);
}

void main() {
  group('compressPhoto', () {
    test('reduz para o maior lado permitido e gera JPEG', () {
      final photo = img.Image(width: 2000, height: 1000);
      img.fill(photo, color: img.ColorRgb8(30, 140, 90));
      final output = compressPhoto(img.encodePng(photo));

      final decoded = img.decodeJpg(output)!;
      expect(decoded.width, MediaLimits.photoMaxSide);
      expect(decoded.height, MediaLimits.photoMaxSide ~/ 2);
      expect(output.length, lessThanOrEqualTo(MediaLimits.photoMaxBytes));
    });

    test('não amplia fotos pequenas', () {
      final photo = img.Image(width: 120, height: 200);
      final decoded = img.decodeJpg(compressPhoto(img.encodePng(photo)))!;
      expect([decoded.width, decoded.height], [120, 200]);
    });

    test('recusa arquivo que não é imagem', () {
      expect(() => compressPhoto(Uint8List.fromList(List.filled(64, 7))),
          throwsA(isA<MediaRejectedException>()));
    });
  });

  group('compressGif', () {
    test('reduz resolução e quadros, mantendo a duração', () {
      final input = _gif(720, 480, 120, frameMs: 50);
      final output = compressGif(input);

      expect(isGif(output), isTrue);
      final decoded = img.decodeGif(output)!;
      expect(decoded.width, MediaLimits.gifMaxSide);
      expect(decoded.height, MediaLimits.gifMaxSide * 480 ~/ 720);
      expect(decoded.numFrames, lessThanOrEqualTo(MediaLimits.gifMaxFrames));
      expect(decoded.numFrames, greaterThan(1));

      final totalMs =
          decoded.frames.fold<int>(0, (sum, f) => sum + f.frameDuration);
      expect(totalMs, closeTo(120 * 50, 100));
      expect(output.length, lessThanOrEqualTo(MediaLimits.gifMaxBytes));
    });

    test('mantém GIF pequeno no tamanho original', () {
      final decoded = img.decodeGif(compressGif(_gif(180, 180, 5)))!;
      expect([decoded.width, decoded.height, decoded.numFrames], [180, 180, 5]);
    });

    test('recusa GIF acima do tamanho de entrada', () {
      final huge = Uint8List(MediaLimits.gifMaxInputBytes + 1)
        ..setAll(0, 'GIF89a'.codeUnits);
      expect(() => compressGif(huge), throwsA(isA<MediaRejectedException>()));
    });

    test('recusa arquivo que não é GIF', () {
      expect(isGif(img.encodePng(img.Image(width: 4, height: 4))), isFalse);
      expect(() => compressGif(img.encodePng(img.Image(width: 4, height: 4))),
          throwsA(isA<MediaRejectedException>()));
    });

    test('o GIF típico do catálogo cabe nos limites', () {
      // Um GIF real do dataset (180×180) passa sem alteração de tamanho.
      final bytes =
          File('assets/exercises/gifs/0001-2gPfomN.gif').readAsBytesSync();
      final output = compressGif(bytes);
      final decoded = img.decodeGif(output)!;
      expect(decoded.width, 180);
      expect(output.length, lessThanOrEqualTo(MediaLimits.gifMaxBytes));
    });
  });

  group('MediaStorage', () {
    late Directory temp;
    late MediaStorage storage;

    setUp(() {
      temp = Directory.systemTemp.createTempSync('media_storage_test');
      storage = MediaStorage(temp);
    });
    tearDown(() => temp.deleteSync(recursive: true));

    test('apaga só arquivos da própria pasta', () async {
      final saved = await storage.saveBytes(Uint8List.fromList([1, 2]), 'jpg');
      final outside = File(p.join(temp.parent.path,
          'fora-${DateTime.now().microsecondsSinceEpoch}.jpg'))
        ..writeAsBytesSync([1]);
      addTearDown(() => outside.existsSync() ? outside.deleteSync() : null);

      await storage.delete(outside.path);
      expect(outside.existsSync(), isTrue);
      await storage.delete(saved);
      expect(File(saved).existsSync(), isFalse);
    });

    test('apaga arquivos sem referência', () async {
      final kept = await storage.saveBytes(Uint8List.fromList([1]), 'gif');
      final orphan = await storage.saveBytes(Uint8List.fromList([2]), 'gif');
      await storage.deleteUnreferenced({kept});
      expect(File(kept).existsSync(), isTrue);
      expect(File(orphan).existsSync(), isFalse);
    });
  });
}
