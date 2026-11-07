import 'dart:convert';

import 'package:ayni_app/core/config/env.dart';
import 'package:flutter_test/flutter_test.dart';

String _jwt(String rol) {
  String b(Object o) => base64Url.encode(utf8.encode(jsonEncode(o)));
  return '${b({'alg': 'HS256'})}.${b({'role': rol})}.firma';
}

void main() {
  String? v(String url, String clave, {bool http = true}) =>
      AyniEnv.validar(url: url, clave: clave, permitirHttp: http);

  test('acepta clave publishable y JWT anon', () {
    expect(v('http://10.0.2.2:54321', 'sb_publishable_abc'), isNull);
    expect(v('https://x.supabase.co', _jwt('anon'), http: false), isNull);
  });

  test('rechaza configuración vacía', () {
    expect(v('', ''), contains('Faltan'));
  });

  test('rechaza clave secreta y JWT service_role', () {
    expect(v('https://x.supabase.co', 'sb_secret_abc'), contains('SECRETA'));
    expect(v('https://x.supabase.co', _jwt('service_role')), contains('anon'));
  });

  test('rechaza http en release', () {
    expect(
      v('http://x.supabase.co', 'sb_publishable_abc', http: false),
      contains('https'),
    );
  });
}
