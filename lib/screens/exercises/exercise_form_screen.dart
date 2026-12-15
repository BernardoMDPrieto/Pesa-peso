import 'package:material_ui/material_ui.dart';

import '../../data/exercises_repository.dart';
import '../../domain/exercise.dart';
import '../../domain/exercise_media.dart';
import '../../domain/muscle_group.dart';
import '../../media/exercise_media_service.dart';
import '../../media/media_limits.dart';
import '../widgets/muscle_map.dart';
import 'widgets/exercise_media_view.dart';

/// Criar / editar exercício.
///
/// Nome e ativação são obrigatórios; descrição e mídia (imagem, GIF ou
/// vídeo) são opcionais. Ao salvar, devolve o [Exercise] salvo pelo
/// `Navigator.pop`, para que a tela de criar treino possa selecioná-lo.
class ExerciseFormScreen extends StatefulWidget {
  const ExerciseFormScreen({
    super.key,
    required this.exercises,
    required this.mediaService,
    this.exercise,
    this.initialName = '',
  });

  final ExercisesRepository exercises;
  final ExerciseMediaService mediaService;

  /// Exercício a editar; `null` para criar um novo.
  final Exercise? exercise;

  /// Nome já preenchido ao criar (ex.: o texto que o usuário pesquisou).
  final String initialName;

  @override
  State<ExerciseFormScreen> createState() => _ExerciseFormScreenState();
}

class _ExerciseFormScreenState extends State<ExerciseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _activationController;
  late final TextEditingController _descriptionController;

  /// Mídia exibida no formulário (a que será salva).
  ExerciseMedia? _media;

  /// Músculos marcados no mapa do corpo.
  late Set<MuscleGroup> _muscles = {...?widget.exercise?.muscles};

  /// Arquivos escolhidos nesta tela: os que não forem salvos são apagados.
  final List<ExerciseMedia> _pickedHere = [];
  bool _processingMedia = false;
  bool _saved = false;

  bool get _isEditing => widget.exercise != null;

  @override
  void initState() {
    super.initState();
    final exercise = widget.exercise;
    _nameController = TextEditingController(
        text: exercise?.name ?? widget.initialName.trim());
    _activationController =
        TextEditingController(text: exercise?.activation ?? '');
    _descriptionController =
        TextEditingController(text: exercise?.description ?? '');
    _media = exercise?.media;
  }

  @override
  void dispose() {
    // Saiu sem salvar (ou trocou a mídia mais de uma vez): apaga os
    // arquivos escolhidos aqui que não ficaram no exercício.
    for (final media in _pickedHere) {
      if (!_saved || media != _media) widget.mediaService.discard(media);
    }
    _nameController.dispose();
    _activationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String? _validateRequired(String? value, String fieldLabel) =>
      (value == null || value.trim().isEmpty) ? 'Informe $fieldLabel.' : null;

  String? _validateName(String? value) {
    final error = _validateRequired(value, 'o nome');
    if (error != null) return error;
    if (widget.exercises.isNameTaken(value!, exceptId: widget.exercise?.id)) {
      return 'Já existe um exercício com este nome.';
    }
    return null;
  }

  Future<void> _chooseMedia() async {
    final origin = await showModalBottomSheet<MediaOrigin>(
      context: context,
      showDragHandle: true,
      builder: (context) =>
          _MediaOriginSheet(canUseCamera: widget.mediaService.canUseCamera),
    );
    if (origin == null || !mounted) return;

    setState(() => _processingMedia = true);
    try {
      final picked = await widget.mediaService.pick(origin);
      if (picked == null || !mounted) return;
      _pickedHere.add(picked);
      setState(() => _media = picked);
    } on MediaRejectedException catch (e) {
      _showMessage(e.message);
    } catch (_) {
      _showMessage('Não foi possível adicionar a mídia.');
    } finally {
      if (mounted) setState(() => _processingMedia = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _save() {
    if (_processingMedia || !_formKey.currentState!.validate()) return;
    final repository = widget.exercises;
    final original = widget.exercise;
    final Exercise saved;
    if (original != null) {
      saved = original.copyWith(
        name: _nameController.text.trim(),
        activation: _activationController.text.trim(),
        description: _descriptionController.text.trim(),
        muscles: Set.unmodifiable(_muscles),
        media: _media,
        removeMedia: _media == null,
      );
      repository.update(saved);
      // A mídia antiga do usuário foi trocada ou removida: libera o espaço.
      final oldMedia = original.media;
      if (oldMedia != null && oldMedia != _media) {
        widget.mediaService.discard(oldMedia);
      }
    } else {
      saved = repository.add(
        name: _nameController.text,
        activation: _activationController.text,
        description: _descriptionController.text,
        muscles: _muscles,
        media: _media,
      );
    }
    _saved = true;
    Navigator.of(context).pop(saved);
  }

  Future<void> _delete() async {
    final exercise = widget.exercise!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir exercício?'),
        content: Text('"${exercise.name}" será removido da sua biblioteca.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final removed = widget.exercises.remove(exercise.id);
    if (removed?.media case final media?) widget.mediaService.discard(media);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar exercício' : 'Novo exercício'),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: 'Excluir exercício',
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        // Coluna (e não ListView): todos os campos ficam montados, então a
        // validação alcança até os que estão fora da tela.
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _MediaSection(
              media: _media,
              processing: _processingMedia,
              onChoose: _chooseMedia,
              onRemove: () => setState(() => _media = null),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _nameController,
              autofocus: !_isEditing && _nameController.text.isEmpty,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Nome',
                hintText: 'Ex.: Supino reto com barra',
                border: OutlineInputBorder(),
              ),
              validator: _validateName,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _activationController,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Ativação',
                hintText: 'Ex.: Peitoral maior, tríceps',
                helperText: 'Músculos que o exercício trabalha.',
                border: OutlineInputBorder(),
              ),
              validator: (v) => _validateRequired(v, 'a ativação'),
            ),
            const SizedBox(height: 24),
            _MuscleSection(
              selected: _muscles,
              onChanged: (muscles) => setState(() => _muscles = muscles),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _descriptionController,
              textCapitalization: TextCapitalization.sentences,
              minLines: 4,
              maxLines: 10,
              decoration: const InputDecoration(
                labelText: 'Descrição (opcional)',
                hintText: 'Como executar o exercício',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _processingMedia ? null : _save,
              icon: const Icon(Icons.check),
              label: Text(_isEditing ? 'Salvar alterações' : 'Criar exercício'),
            ),
          ],
          ),
        ),
      ),
    );
  }
}

/// Músculos trabalhados (opcional): toque no mapa do corpo ou nos nomes.
class _MuscleSection extends StatelessWidget {
  const _MuscleSection({required this.selected, required this.onChanged});

  final Set<MuscleGroup> selected;
  final ValueChanged<Set<MuscleGroup>> onChanged;

  void _toggle(MuscleGroup group) {
    final next = {...selected};
    if (!next.remove(group)) next.add(group);
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Músculos trabalhados (opcional)',
            style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        Text(
          'Toque nos músculos do corpo ou nos nomes abaixo. Eles são '
          'preenchidos na tela do treino a cada série concluída.',
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        MuscleMap(selected: selected, onChanged: onChanged),
        const SizedBox(height: 12),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final group in MuscleGroup.values)
              FilterChip(
                label: Text(group.label),
                selected: selected.contains(group),
                visualDensity: VisualDensity.compact,
                onSelected: (_) => _toggle(group),
              ),
          ],
        ),
      ],
    );
  }
}

/// Mídia da execução (opcional): prévia, trocar e remover.
class _MediaSection extends StatelessWidget {
  const _MediaSection({
    required this.media,
    required this.processing,
    required this.onChoose,
    required this.onRemove,
  });

  final ExerciseMedia? media;
  final bool processing;
  final VoidCallback onChoose;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final current = media;

    if (processing) {
      return Container(
        height: 200,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('Otimizando a mídia…'),
          ],
        ),
      );
    }

    if (current == null) {
      return OutlinedButton.icon(
        onPressed: onChoose,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(96),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        icon: const Icon(Icons.add_photo_alternate_outlined),
        label: const Text('Adicionar imagem, GIF ou vídeo (opcional)'),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExerciseMediaView(media: current, height: 220),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onChoose,
                icon: const Icon(Icons.swap_horiz),
                label: const Text('Trocar'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onRemove,
                icon: const Icon(Icons.hide_image_outlined),
                label: const Text('Remover'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Origens da mídia, com os limites de cada tipo.
class _MediaOriginSheet extends StatelessWidget {
  const _MediaOriginSheet({required this.canUseCamera});

  final bool canUseCamera;

  @override
  Widget build(BuildContext context) {
    final videoLimit = 'Até ${MediaLimits.videoMaxDuration.inSeconds} s e '
        '${formatBytes(MediaLimits.videoMaxBytes)}';
    Widget option(MediaOrigin origin, IconData icon, String title,
            [String? subtitle]) =>
        ListTile(
          leading: Icon(icon),
          title: Text(title),
          subtitle: subtitle == null ? null : Text(subtitle),
          onTap: () => Navigator.of(context).pop(origin),
        );

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (canUseCamera)
              option(MediaOrigin.cameraPhoto, Icons.photo_camera_outlined,
                  'Tirar foto'),
            option(MediaOrigin.galleryPhoto, Icons.photo_outlined,
                'Foto da galeria',
                'Reduzida para ${MediaLimits.photoMaxSide} px'),
            option(MediaOrigin.galleryGif, Icons.gif_box_outlined,
                'GIF da galeria',
                'Reduzido para ${MediaLimits.gifMaxSide} px'),
            if (canUseCamera)
              option(MediaOrigin.cameraVideo, Icons.videocam_outlined,
                  'Gravar vídeo', videoLimit),
            option(MediaOrigin.galleryVideo, Icons.video_library_outlined,
                'Vídeo da galeria', videoLimit),
          ],
        ),
      ),
    );
  }
}
