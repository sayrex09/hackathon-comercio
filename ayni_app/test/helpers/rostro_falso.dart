import 'dart:math';
import 'dart:typed_data';

import 'package:ayni_app/features/familia/rostro/data/camara_rostro.dart';
import 'package:ayni_app/features/familia/rostro/data/motor_rostro.dart';
import 'package:ayni_app/features/familia/rostro/domain/analisis_rostro.dart';
import 'package:ayni_app/features/familia/rostro/domain/vector_facial.dart';
import 'package:flutter/material.dart';

/// Vector de prueba de norma ~1: «personas» distintas (semillas distintas)
/// quedan a más de 1 de distancia; [ruido] lo acerca o aleja un poco.
Float32List vectorDe(int persona, {double ruido = 0, int toma = 0}) {
  final base = Random(persona);
  final r = Random(persona * 1000 + toma + 1);
  final v = Float32List(dimensionRostro);
  for (var i = 0; i < dimensionRostro; i++) {
    v[i] = (base.nextDouble() - 0.5) * 0.3 + (r.nextDouble() - 0.5) * ruido;
  }
  return v;
}

AnalisisRostro caraDe(int persona, {int toma = 0, int caras = 1}) =>
    AnalisisRostro(
      caras: caras,
      ancho: 0.4,
      giro: 2,
      vector: vectorDe(persona, ruido: 0.02, toma: toma),
    );

const sinCara = AnalisisRostro(caras: 0);

/// Motor falso: cada análisis consume el siguiente de [resultados].
class MotorRostroFalso implements MotorRostro {
  final resultados = <AnalisisRostro>[];
  final analizadas = <String>[];
  bool fallarAlPreparar = false;
  int preparado = 0;

  @override
  Future<void> preparar() async {
    preparado++;
    if (fallarAlPreparar) throw const MotorRostroNoDisponible('prueba');
  }

  @override
  Future<AnalisisRostro> analizar(String ruta) async {
    analizadas.add(ruta);
    if (resultados.isEmpty) return sinCara;
    return resultados.removeAt(0);
  }
}

/// Cámara falsa: «fotos» con rutas inventadas; registra cuáles se borraron.
class CamaraRostroFalsa implements CamaraRostro {
  AperturaCamara apertura = AperturaCamara.lista;
  final tomadas = <String>[];
  final descartadas = <String>{};
  int abiertas = 0;
  int cerradas = 0;
  int ajustes = 0;
  bool encendida = false;

  @override
  Future<AperturaCamara> abrir() async {
    abiertas++;
    encendida = apertura == AperturaCamara.lista;
    return apertura;
  }

  @override
  Widget vista() =>
      const ColoredBox(key: Key('vista-camara-falsa'), color: Colors.black);

  @override
  Future<String> tomarFoto() async {
    if (!encendida) throw StateError('cámara apagada');
    final ruta = '/cache/foto_${tomadas.length}.jpg';
    tomadas.add(ruta);
    return ruta;
  }

  @override
  Future<void> descartar(String ruta) async => descartadas.add(ruta);

  @override
  Future<void> cerrar() async {
    cerradas++;
    encendida = false;
  }

  @override
  Future<void> abrirAjustes() async => ajustes++;
}
