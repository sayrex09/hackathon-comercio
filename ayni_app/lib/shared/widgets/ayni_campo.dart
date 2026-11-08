import 'package:flutter/material.dart';

import '../../app/tokens.dart';

/// V4 · Campo: etiqueta arriba, caja de radio 16 y ayuda o error debajo.
class AyniCampo extends StatelessWidget {
  const AyniCampo({
    required this.etiqueta,
    this.controlador,
    this.pista,
    this.ayuda,
    this.error,
    this.validador,
    this.alCambiar,
    this.teclado,
    this.oculto = false,
    this.claveCampo,
    super.key,
  });

  final String etiqueta;
  final TextEditingController? controlador;
  final String? pista;
  final String? ayuda;

  /// Error ya conocido (p. ej. devuelto por el servidor). Pinta el borde.
  final String? error;
  final FormFieldValidator<String>? validador;
  final ValueChanged<String>? alCambiar;
  final TextInputType? teclado;
  final bool oculto;

  /// Se pone en el campo de texto, para ubicarlo en las pruebas.
  final Key? claveCampo;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        etiqueta,
        style: AyniTexto.cuerpoFuerte.copyWith(color: AyniColor.texto),
      ),
      const SizedBox(height: AyniEspacio.e8),
      TextFormField(
        key: claveCampo,
        controller: controlador,
        validator: validador,
        onChanged: alCambiar,
        keyboardType: teclado,
        obscureText: oculto,
        style: AyniTexto.cuerpo.copyWith(color: AyniColor.texto),
        decoration: InputDecoration(
          hintText: pista,
          helperText: ayuda,
          errorText: error,
        ),
      ),
    ],
  );
}
