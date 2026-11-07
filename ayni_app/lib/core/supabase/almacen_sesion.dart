import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../db/cifrado.dart';

/// Espacio del almacén seguro (Android Keystore / iOS Keychain) reservado a
/// la sesión de Supabase. Separado de las claves de las bases de datos.
const espacioSesion = 'ayni_sesion';

/// Clave con la que `supabase_flutter` guarda la sesión por defecto
/// (`sb-<primer segmento del host>-auth-token`). Se reutiliza para encontrar
/// la sesión que versiones anteriores dejaron en SharedPreferences.
String claveSesionSupabase(String url) =>
    'sb-${Uri.parse(url).host.split('.').first}-auth-token';

/// Resultado de la migración desde el almacenamiento anterior (en claro).
enum MigracionSesion {
  /// No había sesión en el almacenamiento anterior.
  sinSesionAnterior,

  /// Se copió al almacén seguro, se comprobó y se borró la copia en claro.
  migrada,

  /// El almacén seguro ya tenía sesión: se borró la copia en claro sobrante.
  copiaAnteriorEliminada,

  /// No se pudo escribir o comprobar en el almacén seguro. La copia en claro
  /// se conserva (no se destruye la sesión) y se reintenta en el próximo
  /// arranque.
  fallida,
}

/// Persistencia de la sesión de Supabase cifrada con el almacén seguro del
/// sistema operativo, en lugar de SharedPreferences en claro.
///
/// Nunca registra el contenido de la sesión (tokens). En [initialize] migra
/// una sesión anterior en claro: copiar → releer y comparar → solo entonces
/// borrar la copia en claro.
class AlmacenSesionSegura extends LocalStorage {
  AlmacenSesionSegura({
    required this.clave,
    required this.seguro,
    this.anterior,
  });

  final String clave;

  /// Almacén cifrado por el sistema operativo (Keystore / Keychain).
  final AlmacenClaves seguro;

  /// Almacenamiento en claro de versiones anteriores: solo se lee y se borra.
  final AlmacenClaves? anterior;

  MigracionSesion? _migracion;

  /// Cómo terminó la migración del último [initialize] (para diagnóstico).
  MigracionSesion? get migracion => _migracion;

  @override
  Future<void> initialize() async {
    _migracion = await _migrar();
  }

  Future<MigracionSesion> _migrar() async {
    final previo = anterior;
    if (previo == null) return MigracionSesion.sinSesionAnterior;
    final String? enClaro;
    try {
      enClaro = await previo.leer(clave);
    } catch (_) {
      return MigracionSesion.fallida;
    }
    if (enClaro == null) return MigracionSesion.sinSesionAnterior;
    try {
      final actual = await seguro.leer(clave);
      if (actual != null) {
        // Una migración anterior se interrumpió después de copiar, o la
        // sesión se renovó después: la del almacén seguro es la vigente.
        await previo.borrar(clave);
        return MigracionSesion.copiaAnteriorEliminada;
      }
      await seguro.escribir(clave, enClaro);
      if (await seguro.leer(clave) != enClaro) return MigracionSesion.fallida;
      await previo.borrar(clave);
      return MigracionSesion.migrada;
    } catch (_) {
      return MigracionSesion.fallida;
    }
  }

  @override
  Future<bool> hasAccessToken() async => await accessToken() != null;

  @override
  Future<String?> accessToken() async {
    try {
      final v = await seguro.leer(clave);
      if (v != null) return v;
    } catch (_) {
      // Ilegible: no se borra (podría recuperarse); se trata como ausente.
    }
    // Solo si la migración falló se usa la copia anterior, sin reescribirla,
    // para no cerrar la sesión de la persona.
    if (_migracion == MigracionSesion.fallida) {
      try {
        return await anterior?.leer(clave);
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  @override
  Future<void> persistSession(String persistSessionString) async {
    // Nunca se escribe en claro. Si el almacén seguro falla, el error sube.
    await seguro.escribir(clave, persistSessionString);
    await _borrarAnterior();
  }

  @override
  Future<void> removePersistedSession() async {
    await seguro.borrar(clave);
    await _borrarAnterior();
  }

  Future<void> _borrarAnterior() async {
    try {
      await anterior?.borrar(clave);
    } catch (_) {
      // Se reintenta en el próximo arranque (initialize).
    }
  }
}

/// Almacén del verificador PKCE (inicio de sesión con OAuth/enlace mágico)
/// en el almacén seguro, en lugar de SharedPreferences en claro.
class AlmacenPkceSeguro extends GotrueAsyncStorage {
  const AlmacenPkceSeguro(this._seguro);

  final AlmacenClaves _seguro;

  static String _k(String key) => 'pkce.$key';

  @override
  Future<String?> getItem({required String key}) => _seguro.leer(_k(key));

  @override
  Future<void> setItem({required String key, required String value}) =>
      _seguro.escribir(_k(key), value);

  @override
  Future<void> removeItem({required String key}) => _seguro.borrar(_k(key));
}

/// SharedPreferences (en claro), usado solo para leer y borrar la sesión que
/// dejaron versiones anteriores de la app. Nunca se escribe en él.
class PreferenciasAnteriores implements AlmacenClaves {
  SharedPreferences? _p;

  Future<SharedPreferences> get _prefs async =>
      _p ??= await SharedPreferences.getInstance();

  @override
  Future<String?> leer(String nombre) async => (await _prefs).getString(nombre);

  @override
  Future<void> escribir(String nombre, String valor) =>
      throw UnsupportedError('No se escribe la sesión en claro');

  @override
  Future<void> borrar(String nombre) async => (await _prefs).remove(nombre);
}

/// Opciones de autenticación de Supabase con la sesión cifrada.
FlutterAuthClientOptions opcionesAuthSeguras(String url) {
  final seguro = AlmacenClavesSeguro(espacio: espacioSesion);
  return FlutterAuthClientOptions(
    localStorage: AlmacenSesionSegura(
      clave: claveSesionSupabase(url),
      seguro: seguro,
      anterior: PreferenciasAnteriores(),
    ),
    pkceAsyncStorage: AlmacenPkceSeguro(seguro),
  );
}
