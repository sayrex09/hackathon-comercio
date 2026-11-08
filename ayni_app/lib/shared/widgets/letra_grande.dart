import 'package:flutter/widgets.dart';

/// Letra del sistema al 130 % o más. A partir de ahí los botones que van al
/// lado de un texto se pasan debajo: en fila no caben en 320–360 dp y el
/// texto queda partido letra por letra o se desborda.
bool letraGrande(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(10) >= 13;
