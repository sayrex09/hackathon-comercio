import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Versión del texto que acepta la persona. Al publicar el texto legal
/// definitivo hay que cambiarla: quien aceptó otra versión vuelve a verlo.
const versionConsentimiento = '2026-11-borrador';

const claveVersionConsentimiento = 'consentimiento.version';
const claveFechaConsentimiento = 'consentimiento.fecha';

/// Se inyecta en `main()`, ya cargado, porque el redirect del router lee el
/// consentimiento de forma síncrona.
final preferenciasProvider = Provider<SharedPreferences>(
  (_) => throw UnimplementedError('Se inyecta en main()'),
);

class Consentimiento {
  const Consentimiento({required this.version, required this.fecha});

  final String version;
  final DateTime fecha;
}

final consentimientoProvider =
    NotifierProvider<ConsentimientoController, Consentimiento?>(
      ConsentimientoController.new,
    );

class ConsentimientoController extends Notifier<Consentimiento?> {
  SharedPreferences get _preferencias => ref.read(preferenciasProvider);

  @override
  Consentimiento? build() {
    final version = _preferencias.getString(claveVersionConsentimiento);
    final fecha = DateTime.tryParse(
      _preferencias.getString(claveFechaConsentimiento) ?? '',
    );
    if (version == null || fecha == null) return null;
    return Consentimiento(version: version, fecha: fecha);
  }

  /// Si aceptó la versión actual del texto.
  bool get vigente => state?.version == versionConsentimiento;

  Future<void> aceptar() async {
    final fecha = DateTime.now().toUtc();
    await _preferencias.setString(
      claveVersionConsentimiento,
      versionConsentimiento,
    );
    await _preferencias.setString(
      claveFechaConsentimiento,
      fecha.toIso8601String(),
    );
    state = Consentimiento(version: versionConsentimiento, fecha: fecha);
  }
}

/// Lo que se puede abrir sin haber aceptado: el propio primer uso y todo lo
/// que necesita quien pide ayuda. El SOS nunca queda detrás del consentimiento.
bool _permitidaSinConsentimiento(Uri destino) {
  const rutas = {
    '/bienvenida',
    '/tutorial',
    '/consentimiento',
    '/cuenta/ingresar',
    '/sos',
    '/cerca',
    '/cola',
  };
  final tipo = destino.queryParameters['tipo'] ?? '';
  return rutas.contains(destino.path) ||
      destino.path.startsWith('/p/') ||
      destino.path.startsWith('/cerca/') ||
      destino.path.startsWith('/sos/') ||
      destino.path.startsWith('/emergencia/') ||
      (destino.path.startsWith('/publicar/') && tipo.startsWith('emergencia_'));
}

/// Destino al que hay que desviar, o `null` si se puede seguir.
String? redirigirPrimerUso({required bool aceptado, required Uri destino}) =>
    aceptado || _permitidaSinConsentimiento(destino) ? null : '/bienvenida';
