import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../../../data/exercise_catalog.dart';
import '../../../domain/exercise_media.dart';

/// Mostra a mídia da execução: imagem, GIF (animado) ou vídeo em loop.
///
/// Mídia do catálogo exibe o crédito exigido pelo dono das imagens.
class ExerciseMediaView extends StatelessWidget {
  const ExerciseMediaView({super.key, required this.media, this.height = 280});

  final ExerciseMedia media;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Widget content = switch (media.type) {
      MediaType.video => _LoopingVideo(path: media.path),
      MediaType.image || MediaType.gif => Image(
          image: media.isAsset
              ? AssetImage(media.path) as ImageProvider
              : FileImage(File(media.path)),
          fit: BoxFit.contain,
          // O catálogo é 180×180: suaviza a ampliação.
          filterQuality: FilterQuality.medium,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => Icon(Icons.broken_image_outlined,
              size: 48, color: theme.colorScheme.outline),
        ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: height,
            // Fundo branco: os GIFs do catálogo têm fundo branco.
            color: media.isAsset
                ? Colors.white
                : theme.colorScheme.surfaceContainerHighest,
            alignment: Alignment.center,
            child: content,
          ),
        ),
        if (media.isAsset)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              ExerciseCatalog.mediaAttribution,
              textAlign: TextAlign.end,
              style: theme.textTheme.labelSmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
      ],
    );
  }
}

/// Vídeo sem som, em loop; tocar pausa e retoma.
class _LoopingVideo extends StatefulWidget {
  const _LoopingVideo({required this.path});

  final String path;

  @override
  State<_LoopingVideo> createState() => _LoopingVideoState();
}

class _LoopingVideoState extends State<_LoopingVideo> {
  late VideoPlayerController _controller;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _open();
  }

  @override
  void didUpdateWidget(_LoopingVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path) {
      _controller.dispose();
      _open();
    }
  }

  void _open() {
    _failed = false;
    _controller = VideoPlayerController.file(File(widget.path));
    final controller = _controller;
    controller.initialize().then((_) async {
      await controller.setLooping(true);
      await controller.setVolume(0);
      await controller.play();
      if (mounted && controller == _controller) setState(() {});
    }).catchError((Object _) {
      if (mounted && controller == _controller) setState(() => _failed = true);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _togglePlay() {
    setState(() {
      _controller.value.isPlaying ? _controller.pause() : _controller.play();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (_failed) {
      return Icon(Icons.videocam_off_outlined, size: 48, color: colors.outline);
    }
    if (!_controller.value.isInitialized) {
      return const CircularProgressIndicator();
    }
    return GestureDetector(
      onTap: _togglePlay,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AspectRatio(
            aspectRatio: _controller.value.aspectRatio,
            child: VideoPlayer(_controller),
          ),
          if (!_controller.value.isPlaying)
            Icon(Icons.play_circle_fill, size: 56, color: colors.primary),
        ],
      ),
    );
  }
}
