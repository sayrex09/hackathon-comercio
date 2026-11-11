import 'package:ayni_app/app/app.dart';
import 'package:ayni_app/core/db/ayni_database.dart';
import 'package:ayni_app/core/db/db_providers.dart';
import 'package:ayni_app/core/location/ubicacion_providers.dart';
import 'package:ayni_app/core/nearby/nearby_providers.dart';
import 'package:ayni_app/core/sync/sync_providers.dart';
import 'package:ayni_app/features/auth/application/auth_providers.dart';
import 'package:ayni_app/features/community/application/comunidad_providers.dart';
import 'package:ayni_app/core/accesibilidad/voz_y_enlaces.dart';
import 'package:ayni_app/features/familia/application/familia_providers.dart';
import 'package:ayni_app/features/familia/data/familia_database.dart';
import 'package:ayni_app/features/familia/data/selector_foto.dart';
import 'package:ayni_app/features/familia/rostro/application/rostro_providers.dart';
import 'package:ayni_app/features/mapa/presentation/mapa_screen.dart';
import 'package:ayni_app/features/mensajes/application/mensajes_providers.dart';
import 'package:ayni_app/features/onboarding/application/onboarding_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_comunidad_falsa.dart';
import 'fake_auth_repository.dart';
import 'gps_falso.dart';
import 'mensajes_falsos.dart';
import 'nearby_falso.dart';
import 'red_falsa.dart';
import 'rostro_falso.dart';
import 'servidor_falso.dart';

/// La app completa con todos los bordes falsos: auth, servidor de sync,
/// API en línea, red, GPS, mapa sin tiles y "Mi familia" en memoria.
class AppPrueba {
  AppPrueba({
    bool hayRed = true,
    String rol = 'vecino',
    bool fallarAuth = false,
    GpsFalso? gps,
    this.familiaCifrada = false,
    this.primerUso = false,
  }) : auth = FakeAuthRepository(fallarAlCrear: fallarAuth, rol: rol),
       srv = ServidorFalso(usuario: null),
       api = ApiComunidadFalsa()..moderador = rol == 'moderador',
       red = RedFalsa(hayRed),
       gps = gps ?? GpsFalso(),
       db = AyniDatabase(NativeDatabase.memory()),
       familia = FamiliaDatabase(NativeDatabase.memory()) {
    api.arriba = hayRed;
    srv.arriba = hayRed;
    relevo.arriba = hayRed;
  }

  /// Falso (lo normal en las pruebas): el consentimiento ya está aceptado.
  final bool primerUso;
  late final SharedPreferences preferencias;

  final FakeAuthRepository auth;
  final ServidorFalso srv;
  final ApiComunidadFalsa api;
  final RedFalsa red;
  final GpsFalso gps;
  final AyniDatabase db;
  final FamiliaDatabase familia;

  /// Nearby nunca toca el plugin real en tests.
  final nearby = TransporteFalso();
  final permisosNearby = PermisosFalsos();

  /// Voz y enlaces externos falsos: registran lo que se habría leído o
  /// abierto (tel:, sms:) sin tocar el sistema.
  final lector = LectorFalso();
  final enlacesAbiertos = <Uri>[];
  final textosCompartidos = <String>[];

  /// «Mi familia» en memoria NO está cifrada; con true se finge que sí,
  /// solo para probar los textos que dependen de ello.
  final bool familiaCifrada;

  /// Cámara/galería falsas: cada elección consume la siguiente foto (null =
  /// la persona canceló) y registra de dónde se pidió.
  final fotosElegidas = <Uint8List?>[];
  final origenesFoto = <OrigenFoto>[];

  /// Reconocimiento facial sin cámara ni modelo: la cámara «toma» rutas
  /// inventadas y el motor devuelve los análisis que se le pongan.
  final motorRostro = MotorRostroFalso();
  final camaraRostro = CamaraRostroFalsa();

  /// Mensajes sin internet: buzón de Supabase en memoria, batería y QR
  /// falsos, y cámara trasera que «toma» rutas inventadas.
  final relevo = RelevoFalso();
  final nativoMensajes = NativoFalso();
  final camaraQr = CamaraQrFalsa();

  void cambiarRed(bool hay) {
    api.arriba = hay;
    srv.arriba = hay;
    relevo.arriba = hay;
    red.cambiar(hay);
  }

  Future<void> arrancar(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(
      primerUso
          ? const {}
          : const {
              claveVersionConsentimiento: versionConsentimiento,
              claveFechaConsentimiento: '2026-11-08T00:00:00.000Z',
            },
    );
    preferencias = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferenciasProvider.overrideWithValue(preferencias),
          authRepositoryProvider.overrideWithValue(auth),
          ayniDatabaseProvider.overrideWithValue(db),
          apiRemotaProvider.overrideWithValue(srv),
          fuenteRedProvider.overrideWithValue(red),
          proveedorGpsProvider.overrideWithValue(gps),
          apiComunidadProvider.overrideWithValue(api),
          mapaConTilesProvider.overrideWithValue(false),
          transporteNearbyProvider.overrideWithValue(nearby),
          permisosNearbyProvider.overrideWithValue(permisosNearby),
          lectorProvider.overrideWithValue(lector),
          abrirEnlaceProvider.overrideWithValue((uri) async {
            enlacesAbiertos.add(uri);
            return true;
          }),
          compartirTextoProvider.overrideWithValue(
            (texto) async => textosCompartidos.add(texto),
          ),
          familiaAbiertaProvider.overrideWith(
            (_) async => FamiliaAbierta(
              db: familia,
              reiniciada: false,
              cifrada: familiaCifrada,
            ),
          ),
          motorRostroProvider.overrideWithValue(motorRostro),
          camaraRostroProvider.overrideWithValue(() => camaraRostro),
          pausaCapturaProvider.overrideWithValue(Duration.zero),
          relevoSobresProvider.overrideWithValue(relevo),
          nativoMensajesProvider.overrideWithValue(nativoMensajes),
          camaraQrProvider.overrideWithValue(() => camaraQr),
          pausaQrProvider.overrideWithValue(Duration.zero),
          selectorFotoProvider.overrideWithValue((origen) async {
            origenesFoto.add(origen);
            return fotosElegidas.isEmpty ? null : fotosElegidas.removeAt(0);
          }),
        ],
        child: const AyniApp(),
      ),
    );
    await tester.pumpAndSettle();
    srv.usuario = auth.sesionActual?.usuarioId;
  }

  Future<void> cerrar(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 10));
    await db.close();
    await familia.close();
  }
}

/// testWidgets con [AppPrueba]: al final desmonta la app y deja correr los
/// timers de cierre de los streams de drift.
void testApp(
  String nombre,
  Future<void> Function(WidgetTester, AppPrueba) cuerpo, {
  bool hayRed = true,
  String rol = 'vecino',
  bool fallarAuth = false,
  GpsFalso Function()? gps,
  bool familiaCifrada = false,
  bool primerUso = false,
}) => testWidgets(timeout: const Timeout(Duration(seconds: 45)), nombre, (
  tester,
) async {
  final app = AppPrueba(
    hayRed: hayRed,
    rol: rol,
    fallarAuth: fallarAuth,
    gps: gps?.call(),
    familiaCifrada: familiaCifrada,
    primerUso: primerUso,
  );
  await app.arrancar(tester);
  try {
    await cuerpo(tester, app);
  } finally {
    await app.cerrar(tester);
  }
});

/// Vuelve al principio de la lista visible.
Future<void> arriba(WidgetTester tester) async {
  await tester.fling(
    find.byType(Scrollable).first,
    const Offset(0, 3000),
    3000,
  );
  await tester.pumpAndSettle();
}

/// Secciones que no están en la barra inferior: se abren desde Inicio.
const _accesosDesdeInicio = {
  'Servicios': ['ir-servicios'],
  'Favores': ['ir-favores'],
  'SOS': ['ir-sos', 'acceso-sos'],
  'Buscar persona': ['ir-buscar-persona'],
  'Tablero': ['ir-tablero'],
  'Directorio': ['ir-directorio'],
  'Recursos': ['ir-recursos'],
};

/// Va a una pestaña de la barra inferior o a una sección que se abre desde
/// Inicio, volviendo antes de cualquier pantalla interior.
Future<void> irA(WidgetTester tester, String destino) async {
  final volver = find.byKey(const Key('encabezado-volver'));
  while (volver.evaluate().isNotEmpty) {
    await tester.tap(volver);
    await tester.pumpAndSettle();
  }
  final claves = _accesosDesdeInicio[destino];
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(claves == null ? destino : 'Inicio'),
    ),
  );
  await tester.pumpAndSettle();
  if (claves == null) return;
  await arriba(tester);
  // Sin internet, Servicios y Favores se eligen en una hoja.
  final hoja = find.byKey(const Key('ir-servicios-favores'));
  if ((destino == 'Servicios' || destino == 'Favores') &&
      hoja.evaluate().isNotEmpty) {
    await tocar(tester, hoja);
  }
  final acceso = claves
      .map((c) => find.byKey(Key(c)))
      .firstWhere((f) => f.evaluate().isNotEmpty);
  await tocar(tester, acceso);
}

/// Hace scroll (también en listas perezosas) hasta dejar el widget
/// centrado en pantalla.
Future<void> ver(WidgetTester tester, Finder f) async {
  if (f.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      f,
      300,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await Scrollable.ensureVisible(tester.element(f), alignment: 0.5);
  await tester.pumpAndSettle();
}

/// Lleva el widget a la vista y lo toca. Antes retira los SnackBar
/// visibles (en el reloj falso no caducan y tapan la parte inferior).
Future<void> tocar(WidgetTester tester, Finder f) async {
  for (final e in find.byType(ScaffoldMessenger).evaluate()) {
    ((e as StatefulElement).state as ScaffoldMessengerState)
        .removeCurrentSnackBar();
  }
  await tester.pumpAndSettle();
  await ver(tester, f);
  await tester.tap(f);
  await tester.pumpAndSettle();
}

class LectorFalso implements Lector {
  final leidos = <String>[];
  @override
  Future<void> leer(String texto) async => leidos.add(texto);
  @override
  Future<void> detener() async {}
}

/// SOS completo como lo haría una persona: mantener 3 s el botón, elegir
/// la categoría y, si [esperar] es false, tocar «Enviar ya» en vez de
/// esperar los 5 s de cancelación.
Future<void> pedirSos(
  WidgetTester tester,
  String categoria, {
  bool esperar = false,
}) async {
  final boton = find.byKey(const Key('boton-sos'));
  await ver(tester, boton);
  await mantenerPresionado(tester, boton, const Duration(milliseconds: 3200));
  final opcion = find.byKey(Key('sos-$categoria'));
  if (opcion.evaluate().isEmpty) {
    await tocar(tester, find.byKey(const Key('sos-otra-urgencia')));
  }
  await tester.ensureVisible(opcion);
  await tester.pumpAndSettle();
  await tester.tap(opcion);
  await tester.pumpAndSettle();
  if (esperar) {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.pumpAndSettle();
  } else {
    await tocar(tester, find.byKey(const Key('sos-enviar-ya')));
  }
}

/// Pulsación sostenida real: frames cada 100 ms (las animaciones solo
/// avanzan con frames; un único pump largo no las mueve).
Future<void> mantenerPresionado(
  WidgetTester tester,
  Finder f,
  Duration duracion,
) async {
  final g = await tester.startGesture(tester.getCenter(f));
  for (var t = 0; t < duracion.inMilliseconds; t += 100) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await g.up();
  await tester.pumpAndSettle();
}
