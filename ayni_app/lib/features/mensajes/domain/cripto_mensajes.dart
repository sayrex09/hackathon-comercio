import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

/// Cifrado de «Mensajes sin internet» (flujo 11). Dart puro, sin plugins.
///
/// - Cada persona tiene dos llaves P-256: una para ACORDAR una clave (ECDH)
///   y otra para FIRMAR (ECDSA con SHA-256 y k determinista, RFC 6979).
/// - Un sobre privado se sella con ECIES: llave efímera P-256, ECDH con la
///   llave de acuerdo del destinatario, HKDF-SHA256 y AES-256-GCM. Quien lo
///   lleva solo ve bytes opacos.
///
/// Se usa `pointycastle`, que ya venía en el árbol de dependencias (lo trae
/// `supabase_flutter`), para no sumar otra biblioteca de criptografía.
final ECDomainParameters _p256 = ECCurve_secp256r1();

/// Bytes de un punto comprimido (0x02/0x03 + X de 32 bytes).
const int bytesPunto = 33;

/// Una llave pública de mensajería: acuerdo (33 B) + firma (33 B).
const int bytesLlavePublica = 2 * bytesPunto;

const _nonce = 12;

Uint8List _bytes(String s) => Uint8List.fromList(utf8.encode(s));

Uint8List sha256(List<int> datos) =>
    SHA256Digest().process(Uint8List.fromList(datos));

String hexDe(List<int> b) =>
    b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();

/// base64url sin `=` (cabe en QR y JSON sin escapar).
String b64(List<int> b) => base64Url.encode(b).replaceAll('=', '');

/// Lanza [FormatException] si no es base64url válido.
Uint8List deB64(String s) {
  final resto = s.length % 4;
  return base64Url.decode(resto == 0 ? s : s + '=' * (4 - resto));
}

Uint8List _entero32(BigInt v) {
  final out = Uint8List(32);
  var x = v;
  for (var i = 31; i >= 0; i--) {
    out[i] = (x & BigInt.from(0xff)).toInt();
    x = x >> 8;
  }
  return out;
}

BigInt _enteroDe(List<int> b) {
  var v = BigInt.zero;
  for (final x in b) {
    v = (v << 8) | BigInt.from(x);
  }
  return v;
}

ECPoint _punto(List<int> b) {
  if (b.length != bytesPunto || (b[0] != 2 && b[0] != 3)) {
    throw const FormatException('Punto inválido');
  }
  final ECPoint? p;
  try {
    p = _p256.curve.decodePoint(b);
  } on Object {
    throw const FormatException('Punto fuera de la curva');
  }
  if (p == null || p.isInfinity) {
    throw const FormatException('Punto inválido');
  }
  return p;
}

/// Escalar aleatorio en [1, n-1].
BigInt _escalar(Random azar) {
  final n = _p256.n;
  while (true) {
    final d = _enteroDe(List.generate(32, (_) => azar.nextInt(256)));
    if (d > BigInt.zero && d < n) return d;
  }
}

Uint8List _comprimido(BigInt d) => (_p256.G * d)!.getEncoded(true);

/// Llave pública de una persona. Su [huella] la identifica; su [etiqueta]
/// es la dirección seudónima con la que los vecinos le hacen llegar sobres.
class LlavePublica {
  LlavePublica._(this.bytes, this._acuerdo, this._firma);

  /// Lanza [FormatException] si no son 66 bytes con dos puntos válidos.
  factory LlavePublica.deBytes(List<int> b) {
    if (b.length != bytesLlavePublica) {
      throw const FormatException('Llave de largo inválido');
    }
    final bytes = Uint8List.fromList(b);
    return LlavePublica._(
      bytes,
      _punto(bytes.sublist(0, bytesPunto)),
      _punto(bytes.sublist(bytesPunto)),
    );
  }

  factory LlavePublica.deTexto(String t) => LlavePublica.deBytes(deB64(t));

  final Uint8List bytes;
  final ECPoint _acuerdo;
  final ECPoint _firma;

  String get texto => b64(bytes);

  /// 64 hex: identifica al contacto en este teléfono.
  String get huella => hexDe(sha256(bytes));

  /// 16 hex: «para» de los sobres. No revela la llave ni el nombre.
  String get etiqueta => etiquetaDe(bytes);

  /// Doce cifras para comparar en persona: «4821 · 7730 · 1956».
  String get codigo => codigoDe(bytes);

  bool verificar(List<int> mensaje, List<int> firma) =>
      verificarFirma(_firma, mensaje, firma);

  @override
  bool operator ==(Object other) =>
      other is LlavePublica && other.texto == texto;

  @override
  int get hashCode => texto.hashCode;
}

String etiquetaDe(List<int> llave) => hexDe(
  sha256([...utf8.encode('ayni-etiqueta-v1'), ...llave.take(bytesPunto)]),
).substring(0, 16);

/// 12 cifras de SHA-256 de la llave, en tres grupos de cuatro.
///
/// Son ~40 bits: bastan para compararlas en persona al momento, no para
/// resistir a quien prepare una llave parecida con mucho tiempo.
String codigoDe(List<int> llave) {
  final h = sha256([...utf8.encode('ayni-codigo-v1'), ...llave]);
  final n = (_enteroDe(h.sublist(0, 8)) % BigInt.from(10).pow(12))
      .toString()
      .padLeft(12, '0');
  return '${n.substring(0, 4)} · ${n.substring(4, 8)} · ${n.substring(8)}';
}

/// Llaves privadas de este teléfono. Nunca salen de la base cifrada.
class IdentidadMensajes {
  IdentidadMensajes._(this._dAcuerdo, this._dFirma)
    : publica = LlavePublica.deBytes([
        ..._comprimido(_dAcuerdo),
        ..._comprimido(_dFirma),
      ]);

  factory IdentidadMensajes.nueva([Random? azar]) {
    final r = azar ?? Random.secure();
    return IdentidadMensajes._(_escalar(r), _escalar(r));
  }

  /// Desde [privadaAcuerdo] y [privadaFirma] (32 bytes cada una).
  factory IdentidadMensajes.deBytes(List<int> acuerdo, List<int> firma) {
    if (acuerdo.length != 32 || firma.length != 32) {
      throw const FormatException('Llave privada inválida');
    }
    final a = _enteroDe(acuerdo);
    final f = _enteroDe(firma);
    if ([a, f].any((d) => d <= BigInt.zero || d >= _p256.n)) {
      throw const FormatException('Llave privada inválida');
    }
    return IdentidadMensajes._(a, f);
  }

  final BigInt _dAcuerdo;
  final BigInt _dFirma;
  final LlavePublica publica;

  Uint8List get privadaAcuerdo => _entero32(_dAcuerdo);
  Uint8List get privadaFirma => _entero32(_dFirma);

  /// Firma ECDSA P-256/SHA-256 determinista: 64 bytes (r‖s, s bajo).
  Uint8List firmar(List<int> mensaje) {
    final s = ECDSASigner(SHA256Digest(), HMac(SHA256Digest(), 64))
      ..init(
        true,
        PrivateKeyParameter<ECPrivateKey>(ECPrivateKey(_dFirma, _p256)),
      );
    final f = s.generateSignature(Uint8List.fromList(mensaje)) as ECSignature;
    final mitad = _p256.n >> 1;
    final sBajo = f.s > mitad ? _p256.n - f.s : f.s;
    return Uint8List.fromList([..._entero32(f.r), ..._entero32(sBajo)]);
  }

  Uint8List _acordar(ECPoint otro) =>
      _entero32((otro * _dAcuerdo)!.x!.toBigInteger()!);
}

bool verificarFirma(ECPoint llave, List<int> mensaje, List<int> firma) {
  if (firma.length != 64) return false;
  final r = _enteroDe(firma.sublist(0, 32));
  final s = _enteroDe(firma.sublist(32));
  if (r <= BigInt.zero || r >= _p256.n || s <= BigInt.zero || s >= _p256.n) {
    return false;
  }
  try {
    final v = ECDSASigner(SHA256Digest())
      ..init(false, PublicKeyParameter<ECPublicKey>(ECPublicKey(llave, _p256)));
    return v.verifySignature(Uint8List.fromList(mensaje), ECSignature(r, s));
  } on Object {
    return false;
  }
}

Uint8List _clave(Uint8List secreto, Uint8List efimera, Uint8List destino) {
  final k = HKDFKeyDerivator(SHA256Digest())
    ..init(
      HkdfParameters(
        secreto,
        32,
        Uint8List.fromList([...efimera, ...destino]),
        _bytes('ayni-sobre-v1'),
      ),
    );
  final out = Uint8List(32);
  k.deriveKey(null, 0, out, 0);
  return out;
}

/// Sella [claro] para [para]: `efímera (33) ‖ nonce (12) ‖ cifrado+etiqueta`.
/// [aad] queda autenticado (si alguien lo cambia, no abre).
Uint8List sellar({
  required LlavePublica para,
  required List<int> claro,
  required List<int> aad,
  Random? azar,
}) {
  final r = azar ?? Random.secure();
  final e = _escalar(r);
  final efimera = _comprimido(e);
  final destino = para.bytes.sublist(0, bytesPunto);
  final secreto = _entero32((para._acuerdo * e)!.x!.toBigInteger()!);
  final nonce = Uint8List.fromList(
    List.generate(_nonce, (_) => r.nextInt(256)),
  );
  final gcm = GCMBlockCipher(AESEngine())
    ..init(
      true,
      AEADParameters(
        KeyParameter(_clave(secreto, efimera, destino)),
        128,
        nonce,
        Uint8List.fromList(aad),
      ),
    );
  return Uint8List.fromList([
    ...efimera,
    ...nonce,
    ...gcm.process(Uint8List.fromList(claro)),
  ]);
}

/// Abre lo que [sellar] produjo para [yo]. `null` si no es para mí o si se
/// alteró algo (cifrado o [aad]).
Uint8List? abrir({
  required IdentidadMensajes yo,
  required List<int> sellado,
  required List<int> aad,
}) {
  if (sellado.length < bytesPunto + _nonce + 16) return null;
  try {
    final efimera = Uint8List.fromList(sellado.sublist(0, bytesPunto));
    final nonce = Uint8List.fromList(
      sellado.sublist(bytesPunto, bytesPunto + _nonce),
    );
    final secreto = yo._acordar(_punto(efimera));
    final gcm = GCMBlockCipher(AESEngine())
      ..init(
        false,
        AEADParameters(
          KeyParameter(
            _clave(secreto, efimera, yo.publica.bytes.sublist(0, bytesPunto)),
          ),
          128,
          nonce,
          Uint8List.fromList(aad),
        ),
      );
    return gcm.process(
      Uint8List.fromList(sellado.sublist(bytesPunto + _nonce)),
    );
  } on Object {
    return null;
  }
}

/// Llave pública de firma suelta (33 bytes), para el canal del barrio.
bool verificarConLlaveFirma(String llaveB64, List<int> msg, List<int> firma) {
  try {
    return verificarFirma(_punto(deB64(llaveB64)), msg, firma);
  } on FormatException {
    return false;
  }
}

/// La llave de firma (33 bytes, base64url) de [publica].
String llaveFirmaDe(LlavePublica publica) =>
    b64(publica.bytes.sublist(bytesPunto));
