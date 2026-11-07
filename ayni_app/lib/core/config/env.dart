import 'dart:convert';

/// Configuración inyectada en compilación:
/// `flutter run --dart-define-from-file=env/local.json`.
/// Solo se acepta la clave pública (anon/publishable); nunca la secreta.
abstract final class AyniEnv {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  /// Devuelve `null` si la configuración es válida o el motivo del rechazo.
  static String? validar({
    required String url,
    required String clave,
    required bool permitirHttp,
  }) {
    if (url.isEmpty || clave.isEmpty) {
      return 'Faltan SUPABASE_URL y/o SUPABASE_ANON_KEY. '
          'Compila con --dart-define-from-file=env/local.json.';
    }
    final uri = Uri.tryParse(url);
    if (uri == null ||
        uri.host.isEmpty ||
        !(uri.scheme == 'https' || uri.scheme == 'http')) {
      return 'SUPABASE_URL no es una URL válida.';
    }
    if (uri.scheme == 'http' && !permitirHttp) {
      return 'En release SUPABASE_URL debe usar https.';
    }
    if (clave.startsWith('sb_secret_')) {
      return 'Se recibió una clave SECRETA de Supabase. '
          'La app solo debe llevar la clave pública (anon/publishable).';
    }
    final partes = clave.split('.');
    if (partes.length == 3) {
      try {
        final payload = jsonDecode(
          utf8.decode(base64Url.decode(base64Url.normalize(partes[1]))),
        ) as Map<String, dynamic>;
        if (payload['role'] != 'anon') {
          return 'La clave JWT tiene rol "${payload['role']}". '
              'Solo se acepta el rol anon.';
        }
      } on Object {
        return 'La clave JWT no se puede leer.';
      }
    }
    return null;
  }
}
