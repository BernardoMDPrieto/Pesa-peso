import 'package:pesa_peso/domain/exercise_media.dart';
import 'package:pesa_peso/media/exercise_media_service.dart';
import 'package:pesa_peso/media/media_limits.dart';

/// Serviço de mídia sem câmera, galeria nem disco, para testes de tela.
class FakeMediaService implements ExerciseMediaService {
  /// Próximo resultado de [pick]: mídia, `null` (cancelou) ou uma
  /// [MediaRejectedException] para lançar.
  Object? nextResult;
  int _sequence = 0;

  final List<MediaOrigin> picked = [];
  final List<ExerciseMedia> discarded = [];

  @override
  bool get canUseCamera => true;

  ExerciseMedia newMedia([MediaType type = MediaType.image]) =>
      ExerciseMedia(type: type, path: 'fake/media-${_sequence++}');

  @override
  Future<ExerciseMedia?> pick(MediaOrigin origin) async {
    picked.add(origin);
    final result = nextResult;
    if (result is MediaRejectedException) throw result;
    return result as ExerciseMedia?;
  }

  @override
  Future<void> discard(ExerciseMedia media) async {
    if (media.isUserFile) discarded.add(media);
  }
}
