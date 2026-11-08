import 'package:flutter/material.dart';

import '../../app/tokens.dart';

/// Abre una hoja inferior con fondo oscuro. Devuelve lo que se le pase a
/// `Navigator.pop`.
Future<T?> mostrarAyniHoja<T>(
  BuildContext context, {
  required String titulo,
  required List<Widget> Function(BuildContext) hijos,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (hoja) => SafeArea(
    child: SingleChildScrollView(
      // El teclado no debe tapar los campos de la hoja.
      padding: EdgeInsets.fromLTRB(
        AyniEspacio.e16,
        AyniEspacio.e24,
        AyniEspacio.e16,
        AyniEspacio.e24 + MediaQuery.viewInsetsOf(hoja).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: AyniEspacio.e12,
        children: [
          Text(
            titulo,
            style: AyniTexto.seccion.copyWith(color: AyniColor.texto),
          ),
          ...hijos(hoja),
        ],
      ),
    ),
  ),
);
