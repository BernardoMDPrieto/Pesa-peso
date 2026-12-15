import 'package:flutter/foundation.dart' show setEquals;
import 'package:material_ui/material_ui.dart';
import 'package:muscle_selector/muscle_selector.dart';

import '../../domain/muscle_group.dart';

/// Mapa do corpo (frente e costas) do pacote `muscle_selector`, com os
/// grupos musculares [selected] preenchidos.
///
/// Com [onChanged], o usuário toca nos músculos para marcar ou desmarcar;
/// sem ele, o mapa só exibe.
class MuscleMap extends StatefulWidget {
  const MuscleMap({
    super.key,
    required this.selected,
    this.onChanged,
    this.maxWidth = 360,
  });

  final Set<MuscleGroup> selected;
  final ValueChanged<Set<MuscleGroup>>? onChanged;
  final double maxWidth;

  /// Altura ÷ largura do desenho (frente e costas lado a lado).
  static const double aspectRatio = 290 / 340;

  @override
  State<MuscleMap> createState() => _MuscleMapState();
}

class _MuscleMapState extends State<MuscleMap> {
  /// O mapa do pacote só lê a seleção inicial ao carregar o SVG. Quando a
  /// seleção muda por fora (ex.: série concluída), a revisão muda a chave
  /// e o mapa é recriado já com a seleção nova.
  int _revision = 0;

  /// Última seleção que o próprio mapa informou (toque do usuário), para
  /// não recriá-lo à toa quando ela volta pelo [MuscleMap.selected].
  Set<MuscleGroup>? _reported;

  @override
  void didUpdateWidget(MuscleMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    final changed = !setEquals(widget.selected, oldWidget.selected);
    if (changed && !setEquals(widget.selected, _reported)) _revision++;
  }

  void _handleChanged(Set<Muscle> muscles) {
    final groups = {
      for (final muscle in muscles) ?MuscleGroup.fromMapId(muscle.id),
    };
    _reported = groups;
    final onChanged = widget.onChanged;
    // O pacote também avisa ao carregar, com a seleção inicial.
    if (onChanged != null && !setEquals(groups, widget.selected)) {
      onChanged(groups);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final groups = MuscleGroup.sorted(widget.selected);
    return Semantics(
      label: groups.isEmpty
          ? 'Mapa do corpo sem músculos marcados'
          : 'Mapa do corpo: ${groups.map((g) => g.label).join(', ')}',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth.isFinite
              ? constraints.maxWidth.clamp(0.0, widget.maxWidth)
              : widget.maxWidth;
          return Center(
            child: SizedBox(
              width: width,
              height: width * MuscleMap.aspectRatio,
              child: MusclePickerMap(
                key: ValueKey(_revision),
                map: Maps.BODY,
                width: width,
                height: width * MuscleMap.aspectRatio,
                isEditing: widget.onChanged == null,
                actAsToggle: true,
                initialSelectedGroups: [for (final g in groups) g.mapKey],
                selectedColor: colors.primary,
                strokeColor: colors.outline,
                onChanged: _handleChanged,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Nomes dos grupos marcados, em chips (ou um aviso quando não há nenhum).
class MuscleChips extends StatelessWidget {
  const MuscleChips({
    super.key,
    required this.selected,
    this.emptyText = 'Nenhum músculo marcado.',
  });

  final Set<MuscleGroup> selected;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (selected.isEmpty) {
      return Text(
        emptyText,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final group in MuscleGroup.sorted(selected))
          Chip(label: Text(group.label), visualDensity: VisualDensity.compact),
      ],
    );
  }
}
