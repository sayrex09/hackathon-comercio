import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'app/config_error_app.dart';
import 'core/config/env.dart';
import 'core/supabase/supabase_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final error = AyniEnv.validar(
    url: AyniEnv.supabaseUrl,
    clave: AyniEnv.supabaseAnonKey,
    permitirHttp: !kReleaseMode,
  );
  if (error != null) {
    runApp(ConfigErrorApp(mensaje: error));
    return;
  }
  await Supabase.initialize(
    url: AyniEnv.supabaseUrl,
    publishableKey: AyniEnv.supabaseAnonKey,
  );
  runApp(
    ProviderScope(
      overrides: [
        supabaseClientProvider.overrideWithValue(Supabase.instance.client),
      ],
      child: const AyniApp(),
    ),
  );
}
