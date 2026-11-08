import 'dart:io';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

enum OrigenFoto { camara, galeria }

/// Devuelve los bytes de una foto elegida por la persona, o null si cancela.
typedef SelectorFoto = Future<Uint8List?> Function(OrigenFoto origen);

/// Selector real (Android): el selector de fotos del sistema o la cámara.
///
/// - No pide permiso de almacenamiento (Photo Picker) y la cámara escribe en
///   la caché privada de la app, no en la galería.
/// - Se reduce a 1280 px y calidad 75 para que quepa en la base cifrada.
/// - El archivo temporal se borra en cuanto se leen los bytes: la foto solo
///   queda dentro de familia.db (cifrada).
Future<Uint8List?> elegirFotoDelSistema(OrigenFoto origen) async {
  final x = await ImagePicker().pickImage(
    source: origen == OrigenFoto.camara
        ? ImageSource.camera
        : ImageSource.gallery,
    maxWidth: 1280,
    maxHeight: 1280,
    imageQuality: 75,
    requestFullMetadata: false,
  );
  if (x == null) return null;
  try {
    return await x.readAsBytes();
  } finally {
    try {
      await File(x.path).delete();
    } on Object {
      // Si no se pudo borrar, lo limpia el sistema con la caché de la app.
    }
  }
}
