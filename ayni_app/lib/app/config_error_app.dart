import 'package:flutter/material.dart';

/// Se muestra en lugar de la app si la configuración no es segura/válida.
class ConfigErrorApp extends StatelessWidget {
  const ConfigErrorApp({required this.mensaje, super.key});

  final String mensaje;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    home: Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('Configuración inválida:\n\n$mensaje'),
        ),
      ),
    ),
  );
}
