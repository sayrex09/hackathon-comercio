import 'package:flutter/material.dart';

// Avisos y confirmaciones compartidos por las pantallas de «Mi familia».
// Como todo features/familia: sin red, sin Supabase, sin sync.

void avisarFamilia(BuildContext c, String t) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(t)));

Future<bool> confirmarFamilia(
  BuildContext c,
  String titulo,
  String texto, {
  String confirmar = 'Eliminar',
  String cancelar = 'Cancelar',
  Key clave = const Key('confirmar-borrado'),
}) async =>
    await showDialog<bool>(
      context: c,
      builder: (d) => AlertDialog(
        // Con letra al 200 % en 320 dp los botones quedaban fuera de la
        // pantalla: el diálogo se desplaza.
        scrollable: true,
        title: Text(titulo),
        content: Text(texto),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: Text(cancelar),
          ),
          FilledButton(
            key: clave,
            onPressed: () => Navigator.pop(d, true),
            child: Text(confirmar),
          ),
        ],
      ),
    ) ??
    false;

/// Ejecuta una escritura y traduce los errores de validación a un aviso.
Future<bool> guardarFamilia(BuildContext c, Future<void> Function() f) async {
  try {
    await f();
    return true;
  } on ArgumentError catch (e) {
    if (c.mounted) avisarFamilia(c, '${e.message}');
  } on Object {
    // Sin el detalle técnico: podría llevar datos del familiar.
    if (c.mounted) {
      avisarFamilia(c, 'No se pudo guardar. Tus datos siguen aquí: reintenta.');
    }
  }
  return false;
}

/// Texto de privacidad. Solo dice «cifrado» si la base se abrió de verdad
/// cifrada (ver `FamiliaAbierta.cifrada`).
String textoPrivacidadFamilia({required bool cifrada}) => cifrada
    ? 'Se guarda solo en este teléfono, cifrado y sin Internet.'
    : 'Se guarda solo en este teléfono y sin Internet.';
