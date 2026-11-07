import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:sqlite3/sqlite3.dart';

/// Dónde se guarda la clave de una base cifrada.
///
/// La implementación real ([AlmacenClavesSeguro]) usa el almacenamiento
/// seguro del sistema operativo (Android Keystore / iOS Keychain). La clave
/// nunca se escribe en SQLite ni en SharedPreferences en claro.
abstract interface class AlmacenClaves {
  /// `null` si no existe. Lanza si existe pero no se puede leer (p. ej. el
  /// usuario canceló el desbloqueo): en ese caso NO hay que regenerarla.
  Future<String?> leer(String nombre);
  Future<void> escribir(String nombre, String valor);
  Future<void> borrar(String nombre);
}

class AlmacenClavesSeguro implements AlmacenClaves {
  /// [espacio] aísla los alias del Keystore y las preferencias de cada base,
  /// de modo que borrar una clave (p. ej. "Mi familia") no afecta a otra.
  AlmacenClavesSeguro({required String espacio})
    : _storage = FlutterSecureStorage(
        aOptions: AndroidOptions(
          // Por defecto el plugin BORRA todo su almacén ante un error de
          // descifrado; preferimos fallar y avisar antes que perder la clave.
          resetOnError: false,
          storageNamespace: espacio,
        ),
        iOptions: const IOSOptions(
          // Solo este dispositivo: la clave no viaja en copias de iCloud.
          accessibility: KeychainAccessibility.first_unlock_this_device,
        ),
      );

  final FlutterSecureStorage _storage;

  @override
  Future<String?> leer(String nombre) async {
    try {
      return await _storage.read(key: nombre);
    } catch (e) {
      // Existe pero no se puede descifrar: NO se regenera (se perderían los
      // datos); se informa.
      throw ErrorBaseCifrada('No se pudo leer la clave de cifrado local', e);
    }
  }

  @override
  Future<void> escribir(String nombre, String valor) =>
      _storage.write(key: nombre, value: valor);

  @override
  Future<void> borrar(String nombre) => _storage.delete(key: nombre);
}

/// Error al abrir una base cifrada; el mensaje es apto para mostrar.
class ErrorBaseCifrada implements Exception {
  ErrorBaseCifrada(this.mensaje, [this.causa]);
  final String mensaje;
  final Object? causa;
  @override
  String toString() =>
      'ErrorBaseCifrada: $mensaje${causa == null ? '' : ' ($causa)'}';
}

final _claveValida = RegExp(r'^[0-9a-f]{64}$');

/// 256 bits aleatorios en hex (Random.secure usa el CSPRNG del sistema).
String generarClaveHex([Random? azar]) {
  final r = azar ?? Random.secure();
  return List.generate(
    32,
    (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}

/// Lee la clave o crea una nueva. Si la base ya existía pero su clave no
/// está (reinstalación, Keystore reiniciado), el archivo es ilegible: se
/// elimina y se devuelve `reiniciada = true` para que la app lo informe.
Future<({String clave, bool reiniciada})> obtenerClave({
  required AlmacenClaves almacen,
  required String nombreClave,
  required File archivo,
}) async {
  final existente = await almacen.leer(nombreClave);
  if (existente != null) {
    if (!_claveValida.hasMatch(existente)) {
      throw ErrorBaseCifrada('La clave guardada no tiene el formato esperado');
    }
    return (clave: existente, reiniciada: false);
  }
  var reiniciada = false;
  if (archivo.existsSync()) {
    await borrarArchivosBase(archivo);
    reiniciada = true;
  }
  final nueva = generarClaveHex();
  await almacen.escribir(nombreClave, nueva);
  if (await almacen.leer(nombreClave) != nueva) {
    throw ErrorBaseCifrada('No se pudo guardar la clave de cifrado');
  }
  return (clave: nueva, reiniciada: reiniciada);
}

/// Borra la base y sus archivos auxiliares (WAL, SHM, journal).
Future<void> borrarArchivosBase(File archivo) async {
  for (final sufijo in ['', '-wal', '-shm', '-journal']) {
    final f = File('${archivo.path}$sufijo');
    if (f.existsSync()) await f.delete();
  }
}

/// Configura una conexión recién abierta: clave, verificación de que el
/// motor realmente cifra, y pragmas de seguridad.
///
/// Es una función de nivel superior porque drift la ejecuta en el isolate
/// de la base de datos.
void configurarConexionCifrada(Database db, String claveHex) {
  if (!_claveValida.hasMatch(claveHex)) {
    throw ErrorBaseCifrada('Clave inválida');
  }
  // La clave va antes que cualquier lectura de la base.
  db.execute("pragma hexkey = '$claveHex'");
  // Con SQLite estándar `PRAGMA hexkey` se ignora en silencio y la base
  // quedaría en claro. sqlite3mc_version() solo existe en SQLite3MultipleCiphers.
  try {
    db.select('select sqlite3mc_version()');
  } on SqliteException catch (e) {
    throw ErrorBaseCifrada(
      'SQLite sin soporte de cifrado: se rechaza abrir la base',
      e,
    );
  }
  try {
    // Con una clave incorrecta esto falla con SQLITE_NOTADB (26).
    db.select('select count(*) from sqlite_master');
  } on SqliteException catch (e) {
    throw ErrorBaseCifrada('No se pudo descifrar la base', e);
  }
  db.execute('pragma foreign_keys = on');
  // Sobrescribe con ceros el contenido borrado (p. ej. al eliminar un miembro).
  db.execute('pragma secure_delete = on');
}

/// Ejecutor drift en un isolate propio, con la base cifrada.
QueryExecutor abrirEjecutorCifrado(File archivo, String claveHex) {
  return NativeDatabase.createInBackground(
    archivo,
    setup: (db) => configurarConexionCifrada(db, claveHex),
  );
}
