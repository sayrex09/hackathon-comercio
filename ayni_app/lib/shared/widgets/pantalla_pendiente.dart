import 'package:flutter/material.dart';

/// Marcador honesto para pantallas aún no migradas desde la PWA.
class PantallaPendiente extends StatelessWidget {
  const PantallaPendiente({
    required this.titulo,
    required this.icono,
    required this.detalle,
    super.key,
  });

  final String titulo;
  final IconData icono;
  final String detalle;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 48),
            const SizedBox(height: 12),
            Text(titulo, style: t.titleLarge),
            const SizedBox(height: 8),
            Text(detalle, textAlign: TextAlign.center, style: t.bodyMedium),
          ],
        ),
      ),
    );
  }
}
