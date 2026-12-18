import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'app/config_error_app.dart';
import 'core/config/env.dart';
import 'core/db/ayni_database.dart';
import 'core/db/cifrado.dart';
import 'core/db/db_providers.dart';
import 'core/supabase/almacen_sesion.dart';
import 'core/supabase/supabase_providers.dart';
import 'features/onboarding/application/onboarding_providers.dart';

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
    // Sesión (tokens) en Android Keystore / iOS Keychain, no en
    // SharedPreferences en claro; migra la sesión de versiones anteriores.
    authOptions: opcionesAuthSeguras(AyniEnv.supabaseUrl),
    // Sin registros de autenticación en logcat, tampoco en debug.
    debug: false,
  );
  // Base local cifrada: se abre antes de la UI para fallar con un mensaje
  // claro (nunca se abre en claro como alternativa).
  final ({AyniDatabase db, bool reiniciada}) base;
  try {
    base = await abrirBaseDeLaApp();
  } on ErrorBaseCifrada catch (e) {
    runApp(ConfigErrorApp(mensaje: 'Almacenamiento local: ${e.mensaje}'));
    return;
  }
  final preferencias = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [
        preferenciasProvider.overrideWithValue(preferencias),
        supabaseClientProvider.overrideWithValue(Supabase.instance.client),
        ayniDatabaseProvider.overrideWithValue(base.db),
        baseReiniciadaProvider.overrideWithValue(base.reiniciada),
      ],
      child: const AyniApp(),
    ),
  );
}
