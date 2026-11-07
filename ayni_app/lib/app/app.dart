import 'package:flutter/material.dart';

import 'theme.dart';

/// Raíz de la app. El router y los providers se conectan en la Fase 2.
class AyniApp extends StatelessWidget {
  const AyniApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ayni',
      debugShowCheckedModeBanner: false,
      theme: AyniTheme.normal,
      home: const Scaffold(body: Center(child: Text('Ayni 2.0'))),
    );
  }
}
