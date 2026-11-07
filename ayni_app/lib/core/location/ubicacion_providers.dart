import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../db/ayni_database.dart';
import '../db/db_providers.dart';
import '../sync/modo.dart';
import '../sync/sync_providers.dart';
import 'geo.dart';
import 'proveedor_gps.dart';

enum FuenteUbicacion {
  /// Punto fijo del barrio demo (igual que la PWA). Nunca es la del usuario.
  referencia,

  /// Lectura del GPS en esta sesión.
  gps,

  /// Última lectura GPS guardada en la base cifrada del teléfono.
  guardada,
}

/// Nivel de precisión mostrado al usuario.
enum NivelPrecision { alta, media, baja, sinGps }

class EstadoUbicacion {
  const EstadoUbicacion({
    required this.ubicacion,
    required this.fuente,
    this.precisionM,
    this.reducida = false,
    this.tomadaEn,
    this.permiso,
    this.buscando = false,
    this.aviso,
  });

  final Ubicacion ubicacion;
  final FuenteUbicacion fuente;
  final double? precisionM;

  /// El usuario concedió solo "ubicación aproximada" (Android 12+).
  final bool reducida;
  final DateTime? tomadaEn;

  /// `null` hasta consultarlo (sin diálogo) al arrancar.
  final PermisoGps? permiso;
  final bool buscando;

  /// Mensaje para el usuario tras una acción (permiso negado, sin señal…).
  final String? aviso;

  bool get esGps => fuente != FuenteUbicacion.referencia;

  NivelPrecision get nivel {
    if (!esGps) return NivelPrecision.sinGps;
    final p = precisionM;
    if (reducida || p == null || p > 100) return NivelPrecision.baja;
    return p <= 30 ? NivelPrecision.alta : NivelPrecision.media;
  }

  String get descripcion {
    final m = precisionM == null ? '' : ' ±${precisionM!.round()} m';
    return switch (fuente) {
      FuenteUbicacion.referencia =>
        'Ubicación de referencia (Miraflores) · sin GPS',
      FuenteUbicacion.gps =>
        reducida ? 'Ubicación aproximada del teléfono$m' : 'GPS$m',
      FuenteUbicacion.guardada =>
        'Última ubicación GPS'
            '${tomadaEn == null ? '' : ' · ${horaCorta(tomadaEn!)}'}$m',
    };
  }

  EstadoUbicacion copiar({
    PermisoGps? permiso,
    bool? buscando,
    String? Function()? aviso,
  }) => EstadoUbicacion(
    ubicacion: ubicacion,
    fuente: fuente,
    precisionM: precisionM,
    reducida: reducida,
    tomadaEn: tomadaEn,
    permiso: permiso ?? this.permiso,
    buscando: buscando ?? this.buscando,
    aviso: aviso != null ? aviso() : this.aviso,
  );
}

final proveedorGpsProvider = Provider<ProveedorGps>(
  (_) => ProveedorGpsGeolocator(),
);

/// Qué hacer cuando cambia la ubicación: volver a descargar la zona.
/// Separado para que los tests no arranquen el motor real.
final alCambiarUbicacionProvider = Provider<Future<void> Function()>(
  (ref) =>
      () => ref.read(syncEngineProvider).sincronizar(),
);

final ubicacionProvider =
    NotifierProvider<UbicacionController, EstadoUbicacion>(
      UbicacionController.new,
    );

/// Ubicación usada por listas, mapa, publicaciones y SOS.
///
/// Privacidad:
/// - Al arrancar solo CONSULTA el permiso (sin diálogo). El diálogo del
///   sistema aparece únicamente cuando el usuario toca "Usar mi GPS".
/// - La lectura se guarda solo en la base local cifrada (para descargar la
///   zona sin red). Nunca se escribe en el perfil del servidor; al servidor
///   solo viaja como ubicación de una publicación o SOS que el usuario crea.
class UbicacionController extends Notifier<EstadoUbicacion> {
  ProveedorGps get _gps => ref.read(proveedorGpsProvider);

  @override
  EstadoUbicacion build() {
    Future.microtask(_cargar);
    return const EstadoUbicacion(
      ubicacion: ubicacionDemo,
      fuente: FuenteUbicacion.referencia,
    );
  }

  Future<void> _cargar() async {
    final guardada = await ref
        .read(ayniDatabaseProvider)
        .leerEstado(DatoSync.ubicacionRef);
    if (!ref.mounted) return;
    if (guardada != null) {
      final m = jsonDecode(guardada) as Map<String, dynamic>;
      if (m['fuente'] == 'gps') {
        state = EstadoUbicacion(
          ubicacion: Ubicacion.desdeJson(guardada),
          fuente: FuenteUbicacion.guardada,
          precisionM: (m['precision'] as num?)?.toDouble(),
          reducida: m['reducida'] == true,
          tomadaEn: m['en'] == null ? null : DateTime.parse(m['en'] as String),
        );
      }
    }
    final p = await _gps.estado();
    if (!ref.mounted) return;
    state = state.copiar(permiso: p);
    // Ya concedido antes: se actualiza sin preguntar nada.
    if (p == PermisoGps.concedido) {
      await _leer(const Duration(seconds: 10), silencioso: true);
    }
  }

  /// Acción explícita del usuario: aquí (y solo aquí) se pide el permiso.
  Future<void> usarGps() async {
    if (state.buscando) return;
    state = state.copiar(buscando: true, aviso: () => null);
    final p = await _gps.solicitar();
    if (!ref.mounted) return;
    if (p != PermisoGps.concedido) {
      state = state.copiar(
        buscando: false,
        permiso: p,
        aviso: () => _avisoPermiso(p),
      );
      return;
    }
    await _leer(const Duration(seconds: 15));
  }

  /// Mejor ubicación disponible para enviar (SOS, publicar) SIN mostrar
  /// diálogos: si ya hay permiso, intenta una lectura fresca y rápida.
  ///
  /// [reutilizarSi]: si la última lectura GPS es más nueva que esto, se usa
  /// sin encender el GPS otra vez (ahorro de batería al publicar seguido).
  Future<Ubicacion> paraEnviar({Duration reutilizarSi = Duration.zero}) async {
    final t = state.tomadaEn;
    if (state.esGps &&
        t != null &&
        DateTime.now().difference(t) < reutilizarSi) {
      return state.ubicacion;
    }
    if (await _gps.estado() == PermisoGps.concedido) {
      await _leer(const Duration(seconds: 6), silencioso: true);
    }
    return state.ubicacion;
  }

  Future<void> abrirAjustes() =>
      _gps.abrirAjustes(state.permiso ?? PermisoGps.denegado);

  void descartarAviso() => state = state.copiar(aviso: () => null);

  Future<void> _leer(Duration limite, {bool silencioso = false}) async {
    state = state.copiar(buscando: true);
    final l = await _gps.leer(limite: limite);
    final reducida = l != null && await _gps.precisionReducida();
    if (!ref.mounted) return;
    if (l == null) {
      state = state.copiar(
        buscando: false,
        permiso: PermisoGps.concedido,
        aviso: silencioso
            ? null
            : () =>
                  'No llegó señal GPS. Se mantiene: ${state.descripcion}. '
                  'Prueba cerca de una ventana.',
      );
      return;
    }
    state = EstadoUbicacion(
      ubicacion: Ubicacion(l.lat, l.lng),
      fuente: FuenteUbicacion.gps,
      precisionM: l.precisionM,
      reducida: reducida,
      tomadaEn: l.tomadaEn,
      permiso: PermisoGps.concedido,
    );
    await ref
        .read(ayniDatabaseProvider)
        .guardarEstado(
          DatoSync.ubicacionRef,
          jsonEncode({
            'lat': l.lat,
            'lng': l.lng,
            'fuente': 'gps',
            'precision': l.precisionM,
            'reducida': reducida,
            'en': l.tomadaEn.toUtc().toIso8601String(),
          }),
          DateTime.now(),
        );
    if (!ref.mounted) return;
    // La zona descargada sigue a la nueva ubicación.
    unawaited(ref.read(alCambiarUbicacionProvider)());
  }

  static String _avisoPermiso(PermisoGps p) => switch (p) {
    PermisoGps.denegado =>
      'Sin permiso de ubicación: se usa la ubicación de referencia. '
          'Puedes activarlo cuando quieras.',
    PermisoGps.denegadoSiempre =>
      'El permiso de ubicación está bloqueado. Actívalo en Ajustes › Apps › '
          'Ayni › Ubicación.',
    PermisoGps.servicioApagado => 'El GPS del teléfono está apagado.',
    PermisoGps.concedido => '',
  };
}

/// Radios de búsqueda (mismos que la PWA, src/lib/tipos.ts RADIOS).
const radiosBusqueda = [500, 1000, 3000, 10000];

String etiquetaRadio(int m) => m >= 1000 ? '${m ~/ 1000} km' : '$m m';

final radioProvider = NotifierProvider<RadioController, int>(
  RadioController.new,
);

class RadioController extends Notifier<int> {
  @override
  int build() {
    Future.microtask(() async {
      final v = await ref
          .read(ayniDatabaseProvider)
          .leerEstado(DatoSync.radioBusqueda);
      final n = int.tryParse(v ?? '');
      if (ref.mounted && n != null && radiosBusqueda.contains(n)) state = n;
    });
    return 1000;
  }

  Future<void> fijar(int m) async {
    state = m;
    await ref
        .read(ayniDatabaseProvider)
        .guardarEstado(DatoSync.radioBusqueda, '$m', DateTime.now());
  }
}
