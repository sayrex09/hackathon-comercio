import 'package:ayni_app/core/location/proveedor_gps.dart';
import 'package:ayni_app/core/sync/api_remota.dart';
import 'package:ayni_app/features/community/data/api_comunidad.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_prueba.dart';
import '../helpers/gps_falso.dart';

/// Fila ajena tal como la devuelve publicaciones_cercanas a un NO
/// autorizado: punto público aproximado y sin contacto.
Map<String, dynamic> filaAjena({
  String id = 'srv-ajeno',
  String tipo = 'favor_pide',
  String? contacto,
}) => {
  'id': id,
  'client_id': 'cid-$id',
  'autor_id': 'otro-vecino',
  'autor_nombre': 'Doña Carmen',
  'tipo': tipo,
  'categoria': tipo == 'emergencia_reporte' ? 'adulto_mayor' : 'compras',
  'titulo': 'Necesito ayuda con compras',
  'descripcion': 'No puedo cargar el agua',
  'lat': -12.1201,
  'lng': -77.0305,
  'radio_m': 1000,
  'estado': 'activa',
  'urgencia': tipo == 'emergencia_reporte' ? 3 : null,
  'emergencia_id': null,
  'creado_en': '2026-11-07T12:00:00Z',
  'avales': 0,
  'avalado_por_mi': false,
  'es_mia': false,
  'contacto': contacto,
};

/// Tira de Inicio hacia abajo, como haría la persona.
Future<void> sincronizar(WidgetTester tester) => arriba(tester);

void main() {
  setUpAll(() {
    WidgetController.hitTestWarningShouldBeFatal = true;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('SOS', () {
    testApp('sin red: SOS en 2 toques, queda "guardado en este teléfono" y '
        'nunca dice entregado; al volver la red pasa a "recibido por el '
        'servidor" una sola vez', (tester, app) async {
      await irA(tester, 'SOS');
      await pedirSos(tester, 'atrapado');

      await ver(tester, find.byKey(const Key('mis-sos')));
      expect(find.byKey(const Key('mis-sos')), findsOneWidget);
      expect(
        find.textContaining('Guardado solo en este teléfono'),
        findsOneWidget,
      );
      expect(find.textContaining('NO enviado'), findsOneWidget);
      for (final prohibido in ['entregado', 'Entregado', 'recibido por']) {
        expect(find.textContaining(prohibido), findsNothing);
      }
      expect(app.srv.llamadasPublicar, 0);

      app.cambiarRed(true);
      await tester.pumpAndSettle();
      expect(find.textContaining('Recibido por el servidor'), findsOneWidget);
      expect(app.srv.filas, hasLength(1));
      expect(app.srv.filas.values.single['tipo'], 'emergencia_reporte');
      expect(app.srv.filas.values.single['categoria'], 'atrapado');

      // Reintentar/forzar otra sincronización no duplica.
      await tocar(tester, find.byKey(const Key('actualizar-mis-sos')));
      expect(app.srv.filas, hasLength(1));
    }, hayRed: false);

    testApp('un SOS que el servidor rechaza aparece como fallido, con su '
        'error, y se puede reintentar desde la cola', (tester, app) async {
      app.srv.erroresProximos.add(
        ErrorRemoto(ClaseError.permanente, 'valor fuera de rango'),
      );
      await irA(tester, 'SOS');
      await pedirSos(tester, 'herido');
      await ver(tester, find.textContaining('No se pudo enviar'));
      expect(find.textContaining('No se pudo enviar'), findsOneWidget);
      expect(app.srv.filas, isEmpty);

      await tocar(tester, find.text('Ver error'));
      expect(find.textContaining('valor fuera de rango'), findsOneWidget);
      await tocar(tester, find.byKey(const Key('reintentar-1')));
      expect(app.srv.filas, hasLength(1));
      expect(
        find.text('Todo lo que creaste ya fue confirmado por el servidor.'),
        findsOneWidget,
      );
    });

    testApp('directorio de recursos descargado se consulta sin red', (
      tester,
      app,
    ) async {
      app.srv.recursos = [
        {
          'id': 'r1',
          'nombre': 'Bomberos Miraflores',
          'tipo': 'bomberos',
          'telefono': '116',
          'lat': -12.12,
          'lng': -77.03,
          'zona': 'Miraflores',
          'direccion': 'Av. Larco',
          'actualizado_en': '2026-11-07T10:00:00Z',
        },
      ];
      await sincronizar(tester);
      app.cambiarRed(false);
      await tester.pumpAndSettle();
      await irA(tester, 'SOS');
      await tocar(tester, find.text('Directorio'));
      expect(find.text('Bomberos Miraflores'), findsOneWidget);
    });
  });

  group('privacidad de ubicación y contacto', () {
    testApp('ajeno sin autorización: ubicación aproximada y contacto '
        'protegido; tras ofrecer ayuda el servidor lo autoriza', (
      tester,
      app,
    ) async {
      app.srv.filas['cid-srv-ajeno'] = filaAjena();
      app.api.detalles['srv-ajeno'] = filaAjena();
      await sincronizar(tester);
      await irA(tester, 'Favores');
      await tester.tap(find.text('Necesito ayuda con compras'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Ubicación aproximada'), findsOneWidget);
      expect(find.byKey(const Key('contacto-oculto')), findsOneWidget);
      expect(find.byKey(const Key('contacto-visible')), findsNothing);

      // El servidor (publicaciones_cercanas) autoriza al que ofreció ayuda.
      app.api.detalles['srv-ajeno'] = filaAjena(contacto: '987654321');
      await tocar(tester, find.byKey(const Key('ofrezco-ayuda')));
      expect(app.srv.respuestas.values.single['tipo'], 'ofrezco_ayuda');
      expect(find.byKey(const Key('contacto-visible')), findsOneWidget);
      expect(find.textContaining('Ubicación aproximada'), findsNothing);
    });

    testApp('sin red el detalle muestra la copia guardada, sin contacto', (
      tester,
      app,
    ) async {
      app.srv.filas['cid-srv-ajeno'] = filaAjena();
      await sincronizar(tester);
      app.cambiarRed(false);
      await tester.pumpAndSettle();
      await irA(tester, 'Favores');
      // Sin red aparece la banda de Nearby y la tarjeta queda bajo el FAB:
      // se desplaza a la vista como haría la persona.
      await tester.ensureVisible(find.text('Necesito ayuda con compras'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Necesito ayuda con compras'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('aviso-detalle')), findsOneWidget);
      expect(find.byKey(const Key('contacto-oculto')), findsOneWidget);
    });
  });

  group('permisos de ubicación', () {
    testApp(
      'navegar por la app y abrir el mapa NO pide permiso; se pide al '
      'tocar "Usar mi GPS" y se muestra la precisión',
      (tester, app) async {
        for (final p in ['Mapa', 'Servicios', 'Favores', 'SOS', 'Inicio']) {
          await irA(tester, p);
        }
        expect(app.gps.solicitudes, 0);
        await irA(tester, 'Mapa');
        expect(find.byKey(const Key('marcador-yo')), findsOneWidget);
        await tester.tap(find.byKey(const Key('usar-gps')));
        await tester.pumpAndSettle();
        expect(app.gps.solicitudes, 1);
        expect(find.textContaining('±12 m'), findsWidgets);
      },
      gps: () => GpsFalso(
        alSolicitar: PermisoGps.concedido,
        lectura: LecturaGps(
          lat: -12.1196,
          lng: -77.03,
          precisionM: 12,
          tomadaEn: DateTime.now(),
        ),
      ),
    );
  });

  group('mapa', () {
    testApp('marcadores de lo guardado, filtrables, con tarjeta al tocar', (
      tester,
      app,
    ) async {
      app.srv.filas['cid-srv-ajeno'] = filaAjena();
      app.srv.filas['cid-srv-sos'] = filaAjena(
        id: 'srv-sos',
        tipo: 'emergencia_reporte',
      );
      await sincronizar(tester);
      await irA(tester, 'Mapa');
      expect(find.byKey(const Key('marcador-srv-ajeno')), findsOneWidget);
      expect(find.byKey(const Key('marcador-srv-sos')), findsOneWidget);
      await tester.tap(find.byKey(const Key('mapa-reportes')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('marcador-srv-ajeno')), findsNothing);
      await tester.tap(find.byKey(const Key('marcador-srv-sos')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('tarjeta-cid-srv-sos')), findsOneWidget);
    });
  });

  group('moderación', () {
    testApp('un vecino no ve el panel', (tester, app) async {
      expect(find.byKey(const Key('ir-moderacion')), findsNothing);
    });

    testApp('moderador declara y cierra; el servidor recibe ambas', (
      tester,
      app,
    ) async {
      app.api.lista.add(
        EmergenciaResumen(
          id: 'em-vieja',
          titulo: 'Inundación previa',
          tipo: 'inundacion',
          radioM: 3000,
          activa: true,
          creadoEn: DateTime.now(),
        ),
      );
      await tocar(tester, find.byKey(const Key('ir-moderacion')));
      await tocar(tester, find.byKey(const Key('em-em-vieja')));
      await tocar(tester, find.byKey(const Key('cerrar-em-vieja')));
      await tocar(tester, find.byKey(const Key('confirmar-cierre')));
      expect(app.api.cerradas, ['em-vieja']);

      // Al cerrar se vuelve al panel, ya sin emergencias activas.
      expect(find.text('Zona normal, sin emergencia.'), findsOneWidget);
      await tocar(tester, find.byKey(const Key('ir-declarar')));
      await tester.tap(find.byKey(const Key('em-tipo-sismo')));
      await tester.enterText(find.byKey(const Key('em-titulo')), 'Sismo 7.0');
      await tocar(tester, find.byKey(const Key('declarar')));
      expect(app.api.declaradas.single['titulo'], 'Sismo 7.0');
      expect(app.api.declaradas.single['tipo'], 'sismo');
      expect(find.text('Emergencia activa'), findsOneWidget);
    }, rol: 'moderador');

    testApp('sin título, se declara con el nombre del tipo; incluye Huaico', (
      tester,
      app,
    ) async {
      await tocar(tester, find.byKey(const Key('ir-moderacion')));
      await tocar(tester, find.byKey(const Key('ir-declarar')));
      await tocar(tester, find.byKey(const Key('em-tipo-huaico')));
      await tocar(tester, find.byKey(const Key('declarar')));
      expect(app.api.declaradas.single['titulo'], 'Huaico');
      expect(app.api.declaradas.single['tipo'], 'huaico');
    }, rol: 'moderador');

    testApp('la emergencia activa muestra los totales del servidor y avisa '
        'antes de cerrar si hay SOS sin respuesta', (tester, app) async {
      app.api.lista.add(
        EmergenciaResumen(
          id: 'em-1',
          titulo: 'Sismo',
          tipo: 'sismo',
          radioM: 2000,
          activa: true,
          creadoEn: DateTime.now(),
        ),
      );
      app.api.resumen = const ResumenEmergencia(
        sosActivos: 5,
        sinRespuesta: 2,
        enCamino: 3,
        voluntarios: 1,
      );
      await tocar(tester, find.byKey(const Key('ir-moderacion')));
      await tocar(tester, find.byKey(const Key('em-em-1')));
      expect(find.text('5 SOS activos'), findsOneWidget);
      expect(find.text('2 todavía sin respuesta'), findsOneWidget);
      expect(find.text('3 con ayuda en camino'), findsOneWidget);
      expect(find.text('1 voluntario'), findsOneWidget);

      await tocar(tester, find.byKey(const Key('cerrar-em-1')));
      expect(
        find.textContaining('Aún hay 2 SOS sin respuesta'),
        findsOneWidget,
      );
      await tocar(tester, find.text('No, mantenerla'));
      expect(app.api.cerradas, isEmpty);
    }, rol: 'moderador');

    testApp('sin saber cuántos SOS quedan, no se afirma que no haya ninguno', (
      tester,
      app,
    ) async {
      app.api.lista.add(
        EmergenciaResumen(
          id: 'em-1',
          titulo: 'Sismo',
          tipo: 'sismo',
          radioM: 2000,
          activa: true,
          creadoEn: DateTime.now(),
        ),
      );
      await tocar(tester, find.byKey(const Key('ir-moderacion')));
      await tocar(tester, find.byKey(const Key('em-em-1')));
      app.api.arriba = false;
      await tocar(tester, find.byKey(const Key('cerrar-em-1')));
      expect(find.textContaining('No pudimos comprobar'), findsOneWidget);
    }, rol: 'moderador');

    testApp('si el servidor niega el rol (42501) no se declara nada y se '
        'muestra el error', (tester, app) async {
      app.api.moderador = false; // la UI cree que sí; el servidor no.
      await tocar(tester, find.byKey(const Key('ir-moderacion')));
      await tocar(tester, find.byKey(const Key('ir-declarar')));
      await tester.enterText(find.byKey(const Key('em-titulo')), 'Falsa');
      await tocar(tester, find.byKey(const Key('declarar')));
      expect(app.api.declaradas, isEmpty);
      expect(find.text('Solo moderadores'), findsOneWidget);
    }, rol: 'moderador');
  });

  group('perfil', () {
    testApp('edita nombre y teléfono por la API; sin ubicación', (
      tester,
      app,
    ) async {
      await tester.tap(find.byKey(const Key('ir-perfil')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('editar-perfil')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('perfil-editar-nombre')),
        'Rosa',
      );
      await tester.enterText(
        find.byKey(const Key('perfil-editar-telefono')),
        '987 654 321',
      );
      await tocar(tester, find.byKey(const Key('perfil-guardar')));
      expect(app.api.perfilActualizado, {
        'nombre': 'Rosa',
        'telefono': '987654321',
      });
      expect(find.text('Perfil actualizado.'), findsOneWidget);
    });
  });
}
