import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

enum AperturaCamara { lista, sinPermiso, sinCamara }

/// Cámara frontal para tomar las fotos del rostro. En pruebas se sustituye
/// por una falsa.
abstract interface class CamaraRostro {
  /// Pide permiso y enciende la cámara.
  Future<AperturaCamara> abrir();

  /// Vista previa (solo después de [abrir] con éxito).
  Widget vista();

  /// Toma una foto y devuelve su ruta (en la caché de la app).
  Future<String> tomarFoto();

  /// Borra la foto: solo se guardan los números, nunca la imagen.
  Future<void> descartar(String ruta);

  Future<void> cerrar();

  /// Ajustes de la app en el sistema, para dar el permiso que se negó.
  Future<void> abrirAjustes();
}

class CamaraRostroReal implements CamaraRostro {
  CameraController? _c;

  @override
  Future<AperturaCamara> abrir() async {
    final permiso = await Permission.camera.request();
    if (!permiso.isGranted) return AperturaCamara.sinPermiso;
    final List<CameraDescription> camaras;
    try {
      camaras = await availableCameras();
    } on CameraException {
      return AperturaCamara.sinCamara;
    }
    if (camaras.isEmpty) return AperturaCamara.sinCamara;
    final frontal = camaras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.front,
      orElse: () => camaras.first,
    );
    final c = CameraController(
      frontal,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
    try {
      await c.initialize();
      await c.setFlashMode(FlashMode.off);
    } on CameraException catch (e) {
      await c.dispose();
      return e.code.startsWith('CameraAccess')
          ? AperturaCamara.sinPermiso
          : AperturaCamara.sinCamara;
    }
    _c = c;
    return AperturaCamara.lista;
  }

  @override
  Widget vista() {
    final c = _c;
    if (c == null || !c.value.isInitialized) return const SizedBox.expand();
    // Llena el recuadro sin deformar la imagen.
    final tam = c.value.previewSize;
    return FittedBox(
      fit: BoxFit.cover,
      clipBehavior: Clip.hardEdge,
      child: SizedBox(
        // previewSize viene en horizontal; la pantalla está en vertical.
        width: tam?.height ?? 480,
        height: tam?.width ?? 640,
        child: CameraPreview(c),
      ),
    );
  }

  @override
  Future<String> tomarFoto() async {
    final c = _c;
    if (c == null) throw StateError('Cámara apagada');
    return (await c.takePicture()).path;
  }

  @override
  Future<void> descartar(String ruta) async {
    try {
      await File(ruta).delete();
    } on FileSystemException {
      // Si no se pudo, la borra el sistema con la caché de la app.
    }
  }

  @override
  Future<void> cerrar() async {
    final c = _c;
    _c = null;
    await c?.dispose();
  }

  @override
  Future<void> abrirAjustes() => openAppSettings();
}
