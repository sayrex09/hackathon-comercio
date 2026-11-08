import 'package:ayni_app/features/familia/data/familia_database.dart';

/// Deja una base actual con la forma exacta de v2 (v3 solo AÑADE columnas
/// en familia_miembros y la tabla fotos_familiares).
Future<void> quitarV3(FamiliaDatabase db) async {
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
