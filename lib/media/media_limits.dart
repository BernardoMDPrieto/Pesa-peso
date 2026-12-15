/// Limites da mídia enviada pelo usuário, calibrados pelo catálogo.
///
/// No exercises-dataset cada execução é um GIF de 180×180 px com mediana
/// de 94 KB e máximo de 233 KB, e cada miniatura um JPG de ~7 KB. As mídias
/// do usuário seguem a mesma ordem de grandeza: no máximo o dobro da
/// resolução do catálogo, para continuar nítidas na tela do celular.
abstract final class MediaLimits {
  /// Maior lado da foto salva (px).
  static const int photoMaxSide = 480;

  /// Qualidade do JPEG salvo (0–100).
  static const int photoJpegQuality = 80;

  /// Tamanho máximo da foto salva.
  static const int photoMaxBytes = 300 * 1024;

  /// Maior lado do GIF salvo (px): o dobro dos 180 px do catálogo.
  static const int gifMaxSide = 360;

  /// Quadros mantidos no GIF salvo; acima disso, quadros são pulados.
  static const int gifMaxFrames = 60;

  /// Tamanho máximo do GIF escolhido, antes de otimizar.
  static const int gifMaxInputBytes = 10 * 1024 * 1024;

  /// Memória máxima para decodificar o GIF (largura × altura × 4 × quadros).
  static const int gifMaxDecodedBytes = 256 * 1024 * 1024;

  /// Tamanho máximo do GIF salvo, depois de otimizado.
  static const int gifMaxBytes = 1024 * 1024;

  /// Duração máxima do vídeo: uma execução cabe com folga em 15 s.
  static const Duration videoMaxDuration = Duration(seconds: 15);

  /// Tamanho máximo do vídeo. Vídeo não é recomprimido no aparelho.
  static const int videoMaxBytes = 20 * 1024 * 1024;
}

/// Mídia recusada; [message] é exibida ao usuário.
class MediaRejectedException implements Exception {
  const MediaRejectedException(this.message);

  final String message;

  @override
  String toString() => 'MediaRejectedException: $message';
}

/// Tamanho em bytes formatado para o usuário (ex.: "1,5 MB").
String formatBytes(int bytes) {
  if (bytes < 1024 * 1024) return '${(bytes / 1024).ceil()} KB';
  final mb = bytes / (1024 * 1024);
  return '${mb.toStringAsFixed(1).replaceAll('.', ',')} MB';
}
