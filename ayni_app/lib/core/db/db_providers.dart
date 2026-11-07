import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'ayni_database.dart';
import 'cifrado.dart';

/// Se sobrescribe en `main()` con la base ya abierta (y en tests con una en
/// memoria). Abrirla antes de `runApp` permite mostrar un error claro si el
/// cifrado falla, en lugar de una pantalla a medio cargar.
final ayniDatabaseProvider = Provider<AyniDatabase>(
  (ref) => throw UnimplementedError('ayniDatabaseProvider sin inicializar'),
);

/// `true` si al arrancar la clave no estaba y la base anterior (ilegible) se
/// recreó vacía. La UI lo informa una vez.
final baseReiniciadaProvider = Provider<bool>((_) => false);

/// Directorio privado de la app (no visible para otras apps ni en la galería;
/// en Android, `files/` del sandbox).
Future<Directory> directorioDatos() => getApplicationSupportDirectory();

Future<({AyniDatabase db, bool reiniciada})> abrirBaseDeLaApp() async {
  final dir = await directorioDatos();
  return abrirAyniDatabase(
    archivo: File(p.join(dir.path, 'ayni.db')),
    almacen: AlmacenClavesSeguro(espacio: 'ayni_principal'),
  );
}
