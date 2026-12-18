import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthException, AuthRetryableFetchException;

import '../../../shared/widgets/ayni_ui.dart';

const _sinConexion = 'No se pudo completar. Revisa tu conexión y reintenta.';

/// Traduce los errores de Supabase, que llegan en inglés.
String mensajeDeAuth(AuthException e) {
  final texto = e.message.toLowerCase();
  if (e is AuthRetryableFetchException) return _sinConexion;
  if (e.code == 'invalid_credentials' || texto.contains('invalid login')) {
    return 'Correo o clave incorrectos.';
  }
  if (e.code == 'email_exists' ||
      e.code == 'user_already_exists' ||
      texto.contains('already')) {
    return 'Ese correo ya tiene una cuenta.';
  }
  return 'No se pudo completar. Revisa tus datos y reintenta.';
}

/// Pantalla de correo y clave, común a verificar la cuenta e ingresar.
class FormularioCuenta extends ConsumerStatefulWidget {
  const FormularioCuenta({
    required this.prefijo,
    required this.titulo,
    required this.texto,
    required this.etiquetaClave,
    required this.textoEnviar,
    required this.enviar,
    required this.alTerminar,
    this.ayudaClave,
    this.pie = const [],
    super.key,
  });

  /// Prefijo de las `Key` de los campos y del botón.
  final String prefijo;
  final String titulo;
  final String texto;
  final String etiquetaClave;
  final String textoEnviar;
  final Future<void> Function(String correo, String clave) enviar;
  final VoidCallback alTerminar;
  final String? ayudaClave;

  /// Lo que va debajo del botón principal.
  final List<Widget> pie;

  @override
  ConsumerState<FormularioCuenta> createState() => _FormularioCuentaState();
}

class _FormularioCuentaState extends ConsumerState<FormularioCuenta> {
  final _correo = TextEditingController();
  final _clave = TextEditingController();
  bool _enviando = false;
  String? _errorCorreo;
  String? _errorClave;
  String? _error;

  @override
  void dispose() {
    _correo.dispose();
    _clave.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    final correo = _correo.text.trim();
    final clave = _clave.text;
    setState(() {
      _errorCorreo = correo.contains('@') ? null : 'Escribe un correo válido.';
      _errorClave = clave.length >= 8 ? null : 'Mínimo 8 letras o números.';
      _error = null;
    });
    if (_errorCorreo != null || _errorClave != null) return;
    setState(() => _enviando = true);
    try {
      await widget.enviar(correo, clave);
      if (mounted) widget.alTerminar();
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = mensajeDeAuth(e));
    } on Object {
      if (mounted) setState(() => _error = _sinConexion);
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    return AyniPantalla(
      lectura: '${widget.titulo}. ${widget.texto}',
      hijos: [
        AyniTitular(titulo: widget.titulo, texto: widget.texto),
        AyniCampo(
          etiqueta: 'Tu correo',
          claveCampo: Key('${widget.prefijo}-correo'),
          controlador: _correo,
          pista: 'rosa@correo.pe',
          teclado: TextInputType.emailAddress,
          error: _errorCorreo,
        ),
        AyniCampo(
          etiqueta: widget.etiquetaClave,
          claveCampo: Key('${widget.prefijo}-clave'),
          controlador: _clave,
          ayuda: widget.ayudaClave,
          oculto: true,
          error: _errorClave,
        ),
        if (error != null) AyniAviso(error, tono: TonoAviso.emergencia),
      ],
      pie: [
        AyniBoton(
          widget.textoEnviar,
          key: Key('${widget.prefijo}-enviar'),
          alPresionar: _enviando ? null : _enviar,
        ),
        ...widget.pie,
      ],
    );
  }
}
