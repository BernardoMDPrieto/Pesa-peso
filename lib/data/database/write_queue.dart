import 'package:flutter/foundation.dart';

/// Fila de gravações no banco, na ordem em que as mudanças aconteceram.
///
/// Os repositórios atualizam a memória na hora (a tela não espera o disco)
/// e enfileiram a gravação aqui. Uma falha é registrada e não impede as
/// próximas gravações.
class WriteQueue {
  Future<void> _last = Future.value();

  void add(String description, Future<void> Function() write) {
    _last = _last.then((_) => write()).catchError((
      Object error,
      StackTrace stack,
    ) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'pesa_peso',
          context: ErrorDescription('ao salvar $description'),
        ),
      );
    });
  }

  /// Completa quando todas as gravações enfileiradas terminarem.
  Future<void> flush() => _last;
}
