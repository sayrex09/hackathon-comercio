import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'router.dart';
import 'theme.dart';

class AyniApp extends ConsumerWidget {
  const AyniApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Ayni',
      debugShowCheckedModeBanner: false,
      theme: AyniTheme.normal,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
