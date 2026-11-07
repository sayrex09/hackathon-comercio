import 'package:ayni_app/core/db/cifrado.dart';

/// Sustituto del Keystore para tests: guarda las claves en memoria.
class AlmacenClavesMemoria implements AlmacenClaves {
  final Map<String, String> valores = {};

  @override
  Future<String?> leer(String nombre) async => valores[nombre];

  @override
  Future<void> escribir(String nombre, String valor) async =>
      valores[nombre] = valor;

  @override
  Future<void> borrar(String nombre) async => valores.remove(nombre);
}
