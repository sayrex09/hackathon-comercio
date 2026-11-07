import 'dart:io';

import 'package:path/path.dart' as p;

import '../../../core/db/cifrado.dart';
import '../../../core/db/db_providers.dart';
import 'familia_database.dart';

/// Espacio propio en el Keystore/Keychain: borrar "Mi familia" destruye su
/// clave sin tocar la de la base principal.
const espacioFamilia = 'ayni_familia';

Future<File> archivoFamilia() async =>
    File(p.join((await directorioDatos()).path, 'familia.db'));

AlmacenClaves almacenFamilia() => AlmacenClavesSeguro(espacio: espacioFamilia);

/// Abre "Mi familia" solo cuando el usuario entra a esa sección.
Future<({FamiliaDatabase db, bool reiniciada})> abrirFamiliaDeLaApp() async =>
    abrirFamiliaDatabase(
      archivo: await archivoFamilia(),
      almacen: almacenFamilia(),
    );
