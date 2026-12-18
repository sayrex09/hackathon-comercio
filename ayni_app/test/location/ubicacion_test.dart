import 'dart:io';

import 'package:ayni_app/core/db/ayni_database.dart';
import 'package:ayni_app/core/db/db_providers.dart';
import 'package:ayni_app/core/location/geo.dart';
import 'package:ayni_app/core/location/proveedor_gps.dart';
import 'package:ayni_app/core/location/ubicacion_providers.dart';
import 'package:ayni_app/core/sync/sync_providers.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/gps_falso.dart';
import '../helpers/red_falsa.dart';
import '../helpers/servidor_falso.dart';

final _lectura = LecturaGps(
  lat: -12.1211,
  lng: -77.0297,
  precisionM: 8,
  tomadaEn: DateTime.utc(2026, 11, 7, 15, 30),
);

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  group('geo (paridad con src/lib/geo.ts)', () {
    test('distancia haversine', () {
      expect(distanciaM(-12.1196, -77.03, -12.1196, -77.03), 0);
      // 0.009° de latitud ≈ 1 km
      expect(distanciaM(-12.1196, -77.03, -12.1106, -77.03), closeTo(1001, 2));
    });
    test('formato de distancia y tiempo', () {
      expect(formatoDistancia(null), '');
      expect(formatoDistancia(30), 'aquí mismo');
      expect(formatoDistancia(344), 'a 340 m');
      expect(formatoDistancia(1250), 'a 1.3 km');
      expect(formatoDistancia(12400), 'a 12 km');
      final ahora = DateTime(2026, 11, 7, 12);
      expect(haceCuanto(ahora, ahora: ahora), 'ahora');
      expect(
        haceCuanto(ahora.subtract(const Duration(minutes: 5)), ahora: ahora),
        'hace 5 min',
      );
      expect(
        haceCuanto(ahora.subtract(const Duration(hours: 3)), ahora: ahora),
        'hace 3 h',
      );
    });
    test('WhatsApp: agrega 51 a números peruanos de 9 dígitos', () {
      expect(
        enlaceWhatsApp('999 000 111', 'hola').toString(),
        'https://wa.me/51999000111?text=hola',
      );
      expect(enlaceWhatsApp('12', 'x'), isNull);
      expect(enlaceWhatsApp(null, 'x'), isNull);
      expect(enlaceTelefono('116').toString(), 'tel:116');
    });
  });

  group('ubicación y permisos', () {
    late AyniDatabase db;
    var descargas = 0;
    final contenedores = <ProviderContainer>[];

    ProviderContainer crear(GpsFalso gps) {
      final c = ProviderContainer(
        overrides: [
          ayniDatabaseProvider.overrideWithValue(db),
          proveedorGpsProvider.overrideWithValue(gps),
          apiRemotaProvider.overrideWithValue(ServidorFalso()),
          fuenteRedProvider.overrideWithValue(RedFalsa(false)),
          alCambiarUbicacionProvider.overrideWithValue(() async => descargas++),
        ],
      );
      contenedores.add(c);
      return c;
    }

    setUp(() => db = AyniDatabase(NativeDatabase.memory()));
    tearDown(() async {
      for (final c in contenedores) {
        c.dispose();
      }
      contenedores.clear();
      await db.close();
    });

    test(
      'al arrancar SOLO consulta el permiso: no muestra el diálogo',
      () async {
        final gps = GpsFalso(permiso: PermisoGps.denegado);
        final c = crear(gps);
        c.read(ubicacionProvider);
        await esperarA(() => c.read(ubicacionProvider).permiso != null);
        expect(gps.consultas, greaterThanOrEqualTo(1));
        expect(gps.solicitudes, 0);
        expect(gps.lecturas, 0);
        final e = c.read(ubicacionProvider);
        expect(e.fuente, FuenteUbicacion.referencia);
        expect(e.nivel, NivelPrecision.sinGps);
        expect(e.descripcion, contains('referencia'));
      },
    );

    test(
      'si el permiso ya estaba concedido, actualiza sin preguntar',
      () async {
        final gps = GpsFalso(permiso: PermisoGps.concedido, lectura: _lectura);
        final c = crear(gps);
        c.read(ubicacionProvider);
        await esperarA(
          () => c.read(ubicacionProvider).fuente == FuenteUbicacion.gps,
        );
        final e = c.read(ubicacionProvider);
        expect(gps.solicitudes, 0);
        expect(e.nivel, NivelPrecision.alta);
        expect(e.descripcion, 'GPS ±8 m');
        await esperarA(() => true);
        final guardado = await db.leerEstado(DatoSync.ubicacionRef);
        expect(guardado, contains('"fuente":"gps"'));
      },
    );

    test('"Usar mi GPS" pide el permiso una sola vez; si el usuario lo niega '
        'se queda la referencia con un aviso y no se lee el GPS', () async {
      final gps = GpsFalso(alSolicitar: PermisoGps.denegado);
      final c = crear(gps);
      c.read(ubicacionProvider);
      await esperarA(() => c.read(ubicacionProvider).permiso != null);
      await c.read(ubicacionProvider.notifier).usarGps();
      final e = c.read(ubicacionProvider);
      expect(gps.solicitudes, 1);
      expect(gps.lecturas, 0);
      expect(e.fuente, FuenteUbicacion.referencia);
      expect(e.aviso, contains('Sin permiso'));
    });

    test('bloqueado ("no volver a preguntar"): remite a Ajustes', () async {
      final gps = GpsFalso(alSolicitar: PermisoGps.denegadoSiempre);
      final c = crear(gps);
      c.read(ubicacionProvider);
      await c.read(ubicacionProvider.notifier).usarGps();
      expect(c.read(ubicacionProvider).aviso, contains('Ajustes'));
      await c.read(ubicacionProvider.notifier).abrirAjustes();
      expect(gps.ajustesAbiertos, 1);
    });

    test('GPS apagado: aviso específico', () async {
      final gps = GpsFalso(alSolicitar: PermisoGps.servicioApagado);
      final c = crear(gps);
      c.read(ubicacionProvider);
      await c.read(ubicacionProvider.notifier).usarGps();
      expect(c.read(ubicacionProvider).aviso, contains('apagado'));
      expect(gps.lecturas, 0);
    });

    test('concedido tras el diálogo: lee y muestra la precisión', () async {
      final gps = GpsFalso(
        alSolicitar: PermisoGps.concedido,
        lectura: _lectura,
      );
      final c = crear(gps);
      c.read(ubicacionProvider);
      await esperarA(() => c.read(ubicacionProvider).permiso != null);
      await c.read(ubicacionProvider.notifier).usarGps();
      final e = c.read(ubicacionProvider);
      expect(e.ubicacion.lat, -12.1211);
      expect(e.precisionM, 8);
      expect(e.nivel, NivelPrecision.alta);
      expect(descargas, greaterThan(0), reason: 'se descarga la nueva zona');
    });

    test('"ubicación aproximada" de Android: nivel bajo y se dice', () async {
      final gps = GpsFalso(
        alSolicitar: PermisoGps.concedido,
        reducida: true,
        lectura: LecturaGps(
          lat: -12.12,
          lng: -77.03,
          precisionM: 1500,
          tomadaEn: DateTime.now(),
        ),
      );
      final c = crear(gps);
      c.read(ubicacionProvider);
      await c.read(ubicacionProvider.notifier).usarGps();
      final e = c.read(ubicacionProvider);
      expect(e.nivel, NivelPrecision.baja);
      expect(e.descripcion, contains('aproximada'));
    });

    test('sin señal: conserva la ubicación anterior y avisa', () async {
      final gps = GpsFalso(alSolicitar: PermisoGps.concedido);
      final c = crear(gps);
      c.read(ubicacionProvider);
      await c.read(ubicacionProvider.notifier).usarGps();
      final e = c.read(ubicacionProvider);
      expect(e.fuente, FuenteUbicacion.referencia);
      expect(e.aviso, contains('No llegó señal'));
    });

    test('tras reiniciar, la última lectura sale de la base cifrada como '
        '"guardada" (aunque ahora no haya permiso)', () async {
      final c1 = crear(
        GpsFalso(permiso: PermisoGps.concedido, lectura: _lectura),
      );
      c1.read(ubicacionProvider);
      await esperarA(
        () => c1.read(ubicacionProvider).fuente == FuenteUbicacion.gps,
      );
      await esperarA(() => true);
      c1.dispose();
      contenedores.remove(c1);

      final gps2 = GpsFalso(permiso: PermisoGps.denegado);
      final c2 = crear(gps2);
      c2.read(ubicacionProvider);
      await esperarA(() => c2.read(ubicacionProvider).permiso != null);
      final e = c2.read(ubicacionProvider);
      expect(e.fuente, FuenteUbicacion.guardada);
      expect(e.ubicacion.lat, -12.1211);
      expect(e.descripcion, contains('Última ubicación GPS'));
      expect(gps2.solicitudes, 0);
    });

    test('paraEnviar() nunca muestra diálogos', () async {
      final gps = GpsFalso(permiso: PermisoGps.denegado);
      final c = crear(gps);
      final u = await c.read(ubicacionProvider.notifier).paraEnviar();
      expect(u.lat, ubicacionDemo.lat);
      expect(gps.solicitudes, 0);
    });

    test('paraEnviar(reutilizarSi:) no enciende el GPS si la lectura es '
        'reciente; sin ese parámetro (SOS) siempre lee', () async {
      final gps = GpsFalso(
        permiso: PermisoGps.concedido,
        lectura: LecturaGps(
          lat: -12.1211,
          lng: -77.0297,
          precisionM: 8,
          tomadaEn: DateTime.now(),
        ),
      );
      final c = crear(gps);
      c.read(ubicacionProvider);
      await esperarA(
        () => c.read(ubicacionProvider).fuente == FuenteUbicacion.gps,
      );
      final n = gps.lecturas;
      final notifier = c.read(ubicacionProvider.notifier);
      await notifier.paraEnviar(reutilizarSi: const Duration(minutes: 10));
      expect(gps.lecturas, n, reason: 'reutilizó la lectura de hace un rato');
      await notifier.paraEnviar();
      expect(gps.lecturas, n + 1);
    });

    test('una lectura vieja no se reutiliza', () async {
      final gps = GpsFalso(permiso: PermisoGps.concedido, lectura: _lectura);
      final c = crear(gps);
      c.read(ubicacionProvider);
      await esperarA(
        () => c.read(ubicacionProvider).fuente == FuenteUbicacion.gps,
      );
      final n = gps.lecturas;
      await c
          .read(ubicacionProvider.notifier)
          .paraEnviar(reutilizarSi: const Duration(minutes: 10));
      expect(gps.lecturas, n + 1);
    });

    test('el radio elegido se conserva', () async {
      final c = crear(GpsFalso());
      expect(c.read(radioProvider), 1000);
      await c.read(radioProvider.notifier).fijar(3000);
      final c2 = crear(GpsFalso());
      c2.read(radioProvider);
      await esperarA(() => c2.read(radioProvider) == 3000);
    });
  });

  test('la ubicación nunca va al perfil remoto: lib/core/location no importa '
      'Supabase ni escribe en "perfiles"', () {
    for (final f in Directory('lib/core/location').listSync()) {
      final s = File(f.path).readAsStringSync();
      expect(s, isNot(contains('supabase')), reason: f.path);
      expect(s, isNot(contains("'perfiles'")), reason: f.path);
    }
  });
}
