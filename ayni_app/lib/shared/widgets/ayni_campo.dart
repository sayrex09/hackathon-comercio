import 'package:flutter/material.dart';

import '../../app/tokens.dart';

/// V4 · Campo: etiqueta arriba, caja de radio 16 y ayuda o error debajo,
/// alineados con el borde de la caja.
class AyniCampo extends StatelessWidget {
  const AyniCampo({
    required this.etiqueta,
    this.controlador,
    this.pista,
    this.ayuda,
    this.error,
    this.alCambiar,
    this.teclado,
    this.oculto = false,
    this.lineas = 1,
    this.claveCampo,
    super.key,
  });

  final String etiqueta;
  final TextEditingController? controlador;
  final String? pista;
  final String? ayuda;

  /// Con valor, pinta el borde en rojo y sustituye a [ayuda].
  final String? error;
  final ValueChanged<String>? alCambiar;
  final TextInputType? teclado;
  final bool oculto;

  /// Alto del campo, en líneas. Crece hasta ese alto; no recorta el texto.
  final int lineas;

  /// Se pone en el campo de texto, para ubicarlo en las pruebas.
  final Key? claveCampo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).inputDecorationTheme;
    final debajo = error ?? ayuda;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: AyniEspacio.e8,
      children: [
        Text(
          etiqueta,
          style: AyniTexto.cuerpoFuerte.copyWith(color: AyniColor.texto),
        ),
        TextField(
          key: claveCampo,
          controller: controlador,
          onChanged: alCambiar,
          keyboardType: teclado,
          obscureText: oculto,
          minLines: oculto ? null : 1,
          maxLines: oculto ? 1 : lineas,
          autocorrect: !oculto && teclado != TextInputType.emailAddress,
          style: AyniTexto.cuerpo.copyWith(color: AyniColor.texto),
          decoration: InputDecoration(
            hintText: pista,
            enabledBorder: error == null ? null : tema.errorBorder,
            focusedBorder: error == null ? null : tema.focusedErrorBorder,
          ),
        ),
        if (debajo != null)
          Text(
            debajo,
            style: AyniTexto.secundario.copyWith(
              color: error == null ? AyniColor.textoSec : AyniColor.emergencia,
            ),
          ),
      ],
    );
  }
}
