import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

enum AperturaQr { lista, sinPermiso, sinCamara }

/// Cámara trasera para leer el código QR de un contacto. Toma una foto,
/// la lee con ML Kit en el teléfono y la borra al instante.
abstract interface class CamaraQr {
  Future<AperturaQr> abrir();
  Widget vista();
  Future<String> tomarFoto();
  Future<void> descartar(String ruta);
  Future<void> cerrar();
  Future<void> abrirAjustes();
}

class CamaraQrReal implements CamaraQr {
  CameraController? _c;

  @override
  Future<AperturaQr> abrir() async {
    final permiso = await Permission.camera.request();
    if (!permiso.isGranted) return AperturaQr.sinPermiso;
    final List<CameraDescription> camaras;
    try {
      camaras = await availableCameras();
    } on CameraException {
      return AperturaQr.sinCamara;
    }
    if (camaras.isEmpty) return AperturaQr.sinCamara;
    final trasera = camaras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.back,
      orElse: () => camaras.first,
    );
    final c = CameraController(
      trasera,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
    try {
      await c.initialize();
      await c.setFlashMode(FlashMode.off);
    } on CameraException catch (e) {
      await c.dispose();
      return e.code.startsWith('CameraAccess')
          ? AperturaQr.sinPermiso
          : AperturaQr.sinCamara;
    }
    _c = c;
    return AperturaQr.lista;
  }

  @override
  Widget vista() {
    final c = _c;
    if (c == null || !c.value.isInitialized) return const SizedBox.expand();
    final tam = c.value.previewSize;
    return FittedBox(
      fit: BoxFit.cover,
      clipBehavior: Clip.hardEdge,
      child: SizedBox(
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
      // La borra el sistema con la caché de la app.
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
