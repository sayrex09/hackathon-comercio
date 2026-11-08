import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/db/ayni_database.dart';
import '../../../core/location/geo.dart';
import '../../../core/sync/modo.dart';
import '../../../core/sync/sync_engine.dart';
import '../domain/catalogo.dart';
import 'api_comunidad.dart';

/// Publicación lista para mostrar: distancia calculada en el teléfono y si
/// la ubicación que tenemos es la aproximada que entrega el servidor.
class PublicacionVista {
  const PublicacionVista(this.p, this.distanciaM);

  final PublicacionLocal p;
  final int distanciaM;

  /// Para publicaciones de otros vecinos el servidor entrega un punto
  /// desplazado 50–150 m (RNF-10), salvo recursos de emergencia y pedidos a
  /// los que respondimos (llegan con contacto aunque su tipo no sea
  /// público). Ante la duda se rotula "aproximada" (nunca al revés): un
  /// moderador ve exacto y aun así lee "aprox.".
  bool get ubicacionAproximada {
    if (p.esMia || p.tipo == 'emergencia_recurso') return false;
    if (tiposPublicos.contains(p.tipo)) return true;
    return p.contacto == null;
  }
}

/// Qué lista se quiere: un grupo de tipos + filtros. Usa tipos simples
/// para servir de clave de provider (igualdad por valor).
typedef FiltroPublicaciones = ({String grupo, String texto, String? categoria});

List<String> tiposDeGrupo(String grupo) => switch (grupo) {
  'servicios' => tiposServicios,
  'favores' => tiposFavores,
  'emergencia' => tiposEmergencia,
  'reportes' => const ['emergencia_reporte'],
  'recursos' => const ['emergencia_recurso'],
  'normales' => tiposNormales,
  _ => const [...tiposNormales, ...tiposEmergencia],
};

String _normalizar(String s) {
  const de = 'áéíóúüñ';
  const a = 'aeiouun';
  final b = StringBuffer();
  for (final c in s.toLowerCase().split('')) {
    final i = de.indexOf(c);
    b.write(i < 0 ? c : a[i]);
  }
  return b.toString();
}

/// Filtra y ordena como `publicaciones_cercanas` (emergencias por urgencia;
/// luego distancia en franjas de 100 m —RF-05—, dentro de la franja más
/// avales, y al final la distancia exacta calculada), pero sobre la caché
/// local: funciona sin red con lo último descargado. La distancia sale del
/// punto que entregó el servidor: aproximado para terceros.
List<PublicacionVista> filtrarYOrdenar(
  List<PublicacionLocal> filas, {
  required Ubicacion centro,
  required int radioM,
  required FiltroPublicaciones filtro,
}) {
  final tiposOk = tiposDeGrupo(filtro.grupo).toSet();
  final q = _normalizar(filtro.texto.trim());
  final out = <PublicacionVista>[];
  for (final p in filas) {
    if (!tiposOk.contains(p.tipo)) continue;
    if (p.estado != 'activa' && p.estado != 'en_atencion') continue;
    if (filtro.categoria != null && p.categoria != filtro.categoria) continue;
    if (q.isNotEmpty) {
      final hay = _normalizar(
        '${p.titulo} ${p.descripcion ?? ''} ${etiquetaCategoria(p.categoria)} '
        '${p.autorNombre}',
      );
      if (!hay.contains(q)) continue;
    }
    final d = distanciaM(centro.lat, centro.lng, p.lat, p.lng);
    // Las propias siempre se ven (aunque se haya movido la referencia).
    if (d > radioM && !p.esMia) continue;
    out.add(PublicacionVista(p, d));
  }
  int peso(PublicacionVista v) =>
      v.p.tipo.startsWith('emergencia_') ? (v.p.urgencia ?? 1) : 0;
  out.sort((a, b) {
    final u = peso(b).compareTo(peso(a));
    if (u != 0) return u;
    final franja = (a.distanciaM ~/ 100).compareTo(b.distanciaM ~/ 100);
    if (franja != 0) return franja;
    final av = b.p.avales.compareTo(a.p.avales);
    if (av != 0) return av;
    return a.distanciaM.compareTo(b.distanciaM);
  });
  return out;
}

/// Operación de la cola local, para la pantalla "Envíos pendientes".
class OperacionCola {
  const OperacionCola({
    required this.origen,
    required this.seq,
    required this.tipo,
    required this.descripcion,
    required this.estado,
    required this.intentos,
    required this.creadoEn,
    this.ref,
    this.ultimoError,
    this.proximoIntentoEn,
  });

  /// 'outbox' (creaciones) o 'accion' (aval, respuesta, estado).
  final String origen;
  final int seq;
  final String tipo;

  /// Publicación afectada, en las acciones; id de la entidad, en `outbox`.
  final String? ref;
  final String descripcion;
  final String estado;
  final int intentos;
  final DateTime creadoEn;
  final String? ultimoError;
  final DateTime? proximoIntentoEn;

  bool get fallida => estado == 'fallida';
}

class ComunidadRepositorio {
  ComunidadRepositorio(this._db, this._api, {DateTime Function()? reloj})
    : _reloj = reloj ?? DateTime.now;

  final AyniDatabase _db;
  final ApiComunidad _api;
  final DateTime Function() _reloj;

  Stream<List<PublicacionLocal>> vigilarTodas() =>
      _db.select(_db.publicaciones).watch();

  Stream<PublicacionLocal?> vigilarPublicacion(String id) =>
      (_db.select(_db.publicaciones)
            ..where((p) => p.id.equals(id) | p.clientId.equals(id))
            ..limit(1))
          .watchSingleOrNull();

  Stream<List<RecursoLocal>> vigilarRecursos() =>
      (_db.select(_db.recursosEmergencia)..orderBy([
            (r) => OrderingTerm.asc(r.orden),
            (r) => OrderingTerm.asc(r.nombre),
          ]))
          .watch();

  Stream<List<ReporteSosLocal>> vigilarMisSos(String autorId) =>
      (_db.select(_db.reportesSos)
            ..where((s) => s.autorId.equals(autorId))
            ..orderBy([(s) => OrderingTerm.desc(s.creadoEn)]))
          .watch();

  /// Estado en el servidor (activa / en atención / resuelta…) de una
  /// publicación propia, si está en la caché.
  Stream<Map<String, String>> vigilarEstadosPropios() =>
      (_db.select(_db.publicaciones)..where((p) => p.esMia.equals(true)))
          .watch()
          .map((l) => {for (final p in l) p.clientId: p.estado});

  Stream<List<OperacionCola>> vigilarCola() {
    final q = _db.customSelect(
      "select 'outbox' as origen, seq, tipo, entidad_id as ref, payload, "
      'estado, intentos, ultimo_error, proximo_intento_en, creado_en '
      'from outbox '
      'union all '
      "select 'accion', seq, tipo, publicacion_id, payload, estado, "
      'intentos, ultimo_error, proximo_intento_en, creado_en '
      'from acciones_pendientes '
      'order by creado_en',
      readsFrom: {_db.outbox, _db.accionesPendientes},
    );
    return q.watch().map(
      (filas) => [
        for (final f in filas)
          OperacionCola(
            origen: f.read<String>('origen'),
            seq: f.read<int>('seq'),
            tipo: f.read<String>('tipo'),
            ref: f.readNullable<String>('ref'),
            descripcion: _describir(
              f.read<String>('tipo'),
              f.read<String>('payload'),
            ),
            estado: f.read<String>('estado'),
            intentos: f.read<int>('intentos'),
            ultimoError: f.readNullable<String>('ultimo_error'),
            proximoIntentoEn: f.readNullable<DateTime>('proximo_intento_en'),
            creadoEn: f.read<DateTime>('creado_en'),
          ),
      ],
    );
  }

  static String _describir(String tipo, String payload) {
    Map<String, dynamic> m;
    try {
      m = jsonDecode(payload) as Map<String, dynamic>;
    } on FormatException {
      m = const {};
    }
    String? campo(String k) => m[k]?.toString();

    return switch (tipo) {
      'sos' => 'SOS: ${etiquetaCategoria(campo('p_categoria') ?? 'otro')}',
      'publicar' => 'Publicación: ${campo('p_titulo') ?? ''}',
      'aval' => 'Aval a un vecino',
      'respuesta' => switch (campo('tipo')) {
        'ofrezco_ayuda' => 'Ofrecimiento de ayuda',
        'voy_en_camino' => '"Voy en camino"',
        _ => 'Comentario',
      },
      'estado' => 'Cambio de estado: ${estados[campo('estado')] ?? ''}',
      _ => tipo,
    };
  }

  /// Reintenta UNA operación fallida (vuelve a pendiente, intentos a 0).
  Future<void> reintentar(OperacionCola op) async {
    if (op.origen == 'outbox') {
      await (_db.update(_db.outbox)..where((o) => o.seq.equals(op.seq))).write(
        const OutboxCompanion(
          estado: Value('pendiente'),
          intentos: Value(0),
          proximoIntentoEn: Value(null),
        ),
      );
      if (op.tipo == 'sos') {
        final item = await (_db.select(
          _db.outbox,
        )..where((o) => o.seq.equals(op.seq))).getSingleOrNull();
        if (item != null) {
          await (_db.update(_db.reportesSos)
                ..where((s) => s.id.equals(item.entidadId)))
              .write(const ReportesSosCompanion(estado: Value('pendiente')));
        }
      }
    } else {
      await (_db.update(
        _db.accionesPendientes,
      )..where((a) => a.seq.equals(op.seq))).write(
        const AccionesPendientesCompanion(
          estado: Value('pendiente'),
          intentos: Value(0),
          proximoIntentoEn: Value(null),
        ),
      );
    }
  }

  /// Descarta una operación FALLIDA que no sea un SOS (un SOS nunca se
  /// descarta desde aquí: se reintenta). Si era una publicación aún no
  /// enviada, también se borra su copia local.
  Future<void> descartar(OperacionCola op) async {
    if (!op.fallida || op.tipo == 'sos') {
      throw StateError('Solo se descartan operaciones fallidas que no son SOS');
    }
    await _db.transaction(() async {
      if (op.origen == 'outbox') {
        final item = await (_db.select(
          _db.outbox,
        )..where((o) => o.seq.equals(op.seq))).getSingleOrNull();
        if (item == null) return;
        await (_db.delete(
          _db.publicaciones,
        )..where((p) => p.clientId.equals(item.entidadId) & p.pendiente)).go();
        await (_db.delete(_db.outbox)..where((o) => o.seq.equals(op.seq))).go();
      } else {
        await (_db.delete(
          _db.accionesPendientes,
        )..where((a) => a.seq.equals(op.seq))).go();
      }
    });
  }

  // ---- en línea --------------------------------------------------------

  /// Pide al servidor la versión de la publicación que nos corresponde ver
  /// y la guarda en la caché (para consultarla sin red). Devuelve `false`
  /// si ya no existe.
  Future<bool> refrescar(String id, Ubicacion centro) async {
    final f = await _api.detalle(id: id, lat: centro.lat, lng: centro.lng);
    if (f == null) return false;
    final c = SyncEngine.companionDesdeServidor(f, _reloj());
    await _db
        .into(_db.publicaciones)
        .insert(
          c,
          onConflict: DoUpdate((_) => c, target: [_db.publicaciones.clientId]),
        );
    return true;
  }

  /// Refresca el estado de mis publicaciones/SOS ya enviados (aunque ya no
  /// estén activos ni en la zona descargada).
  Future<int> refrescarPropias(Ubicacion centro) async {
    final mias = await (_db.select(
      _db.publicaciones,
    )..where((p) => p.esMia.equals(true) & p.pendiente.equals(false))).get();
    var n = 0;
    for (final p in mias) {
      if (await refrescar(p.id, centro)) n++;
    }
    return n;
  }

  Future<List<Respuesta>> respuestas(String publicacionId) =>
      _api.respuestas(publicacionId);
}
