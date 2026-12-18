import 'package:ayni_app/features/familia/data/familia_database.dart';

/// Deja una base actual con la forma exacta de v2 (v3 solo AÑADE columnas
/// en familia_miembros y la tabla fotos_familiares).
/// Lleva una base recién creada a la forma exacta de v3 (v4 solo AÑADE las
/// tablas del reconocimiento facial).
Future<void> quitarV4(FamiliaDatabase db) async {
  await db.customStatement('DROP TABLE muestras_rostro');
  await db.customStatement('DROP TABLE ajustes_rostro');
}

Future<void> quitarV3(FamiliaDatabase db) async {
  await quitarV4(db);
  await db.customStatement('DROP TABLE fotos_familiares');
  for (final c in const [
    'fecha_nacimiento',
    'nacimiento_aproximado',
    'contacto_tipo',
    'contacto_telefono',
    'contacto_miembro_id',
  ]) {
    await db.customStatement('ALTER TABLE familia_miembros DROP COLUMN $c');
  }
}
