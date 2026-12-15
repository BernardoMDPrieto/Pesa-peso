import 'package:material_ui/material_ui.dart';

/// Tema único do app (Q31: somente escuro).
final ThemeData darkTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFFFF7A1A),
    brightness: Brightness.dark,
  ),
);
