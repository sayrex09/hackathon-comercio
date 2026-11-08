import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../db/ayni_database.dart';

/// Tipos de publicación que acepta el servidor (check de `publicaciones.tipo`).
const tiposPublicacion = {
  'servicio',
  'recomendacion',
  'favor_pide',
  'favor_ofrece',
  'emergencia_reporte',
  'emergencia_recurso',
};

const _tiposRespuesta = {'comentario', 'ofrezco_ayuda', 'voy_en_camino'};
const _estados = {'activa', 'en_atencion', 'resuelta', 'cerrada'};

/// Registra operaciones SIEMPRE en local primero (funciona sin red). El
/// [SyncEngine] las envía después. Cada operación lleva un `opId` (uuid v4)
/// que viaja al servidor como clave de idempotencia.
class ColaOffline {
  ColaOffline(this._db, {DateTime Function()? reloj, Uuid? uuid})
    : _reloj = reloj ?? DateTime.now,
      _uuid = uuid ?? const Uuid();

  final AyniDatabase _db;
  final DateTime Function() _reloj;
  final Uuid _uuid;

  /// Crea una publicación propia: visible al instante en local
  /// (`pendiente = true`) y encolada para enviar. Devuelve su `client_id`.
  Future<String> crearPublicacion({
    required String autorId,
    required String tipo,
    required String titulo,
    required double lat,
    required double lng,
    String categoria = 'otro',
    String? descripcion,
    String? precioRef,
    String? contacto,
    int radioM = 1000,
    int? urgencia,
    String? emergenciaId,
  }) async {
    final t = titulo.trim();
    final d = descripcion?.trim();
    if (!tiposPublicacion.contains(tipo)) {
      throw ArgumentError.value(tipo, 'tipo');
    }
    if (t.length < 3 || t.length > 80) {
      throw ArgumentError('El título debe tener entre 3 y 80 caracteres');
    }
    if (d != null && d.length > 1000) {
      throw ArgumentError('La descripción admite hasta 1000 caracteres');
    }
    if (urgencia != null && (urgencia < 1 || urgencia > 3)) {
      throw ArgumentError.value(urgencia, 'urgencia');
    }
    final clientId = _uuid.v4();
    final ahora = _reloj();
    final params = <String, dynamic>{
      'p_client_id': clientId,
      'p_tipo': tipo,
      'p_titulo': t,
      'p_lat': lat,
      'p_lng': lng,
      'p_categoria': categoria,
      'p_descripcion': (d == null || d.isEmpty) ? null : d,
      'p_precio_ref': precioRef,
      'p_contacto': contacto,
      'p_radio_m': radioM,
      'p_urgencia': urgencia,
      'p_emergencia_id': emergenciaId,
    };
    await _db.transaction(() async {
      await _db
          .into(_db.publicaciones)
          .insert(
            PublicacionesCompanion.insert(
              id: clientId,
              clientId: clientId,
              autorId: autorId,
              autorNombre: const Value('Tú'),
              tipo: tipo,
              categoria: Value(categoria),
              titulo: t,
              descripcion: Value(params['p_descripcion'] as String?),
              precioRef: Value(precioRef),
              contacto: Value(contacto),
              lat: lat,
              lng: lng,
              radioM: Value(radioM),
              urgencia: Value(urgencia),
              emergenciaId: Value(emergenciaId),
              creadoEn: ahora,
              esMia: const Value(true),
              pendiente: const Value(true),
            ),
          );
      await _db
          .into(_db.outbox)
          .insert(
            OutboxCompanion.insert(
              opId: clientId,
              tipo: 'publicar',
              entidadId: clientId,
              autorId: autorId,
              payload: jsonEncode(params),
              creadoEn: ahora,
            ),
          );
    });
    return clientId;
  }

  /// Reporte SOS: se guarda en `reportes_sos` (historial propio, sirve sin
  /// red) y se envía como publicación `emergencia_reporte`.
  Future<String> crearSos({
    required String autorId,
    required String categoria,
    required double lat,
    required double lng,
    String? descripcion,
    int urgencia = 3,
    String? emergenciaId,
    String? titulo,
    int radioM = 1000,
  }) async {
    late String id;
    await _db.transaction(() async {
      id = await crearPublicacion(
        autorId: autorId,
        tipo: 'emergencia_reporte',
        titulo: titulo ?? 'SOS: $categoria',
        lat: lat,
        lng: lng,
        categoria: categoria,
        descripcion: descripcion,
        urgencia: urgencia,
        emergenciaId: emergenciaId,
        radioM: radioM,
      );
      await (_db.update(_db.outbox)..where((o) => o.opId.equals(id))).write(
        const OutboxCompanion(tipo: Value('sos')),
      );
      await _db
          .into(_db.reportesSos)
          .insert(
            ReportesSosCompanion.insert(
              id: id,
              autorId: autorId,
              categoria: categoria,
              descripcion: Value(descripcion),
              lat: lat,
              lng: lng,
              urgencia: Value(urgencia),
              emergenciaId: Value(emergenciaId),
              creadoEn: _reloj(),
            ),
          );
    });
    return id;
  }

  /// Retira un SOS que AÚN NO salió del teléfono (outbox `pendiente` o
  /// `fallida`): borra la operación, la copia local y el reporte, en una
  /// transacción. Si ya se está enviando (`enviando`) o ya llegó al
  /// servidor, no toca nada y devuelve false: entonces hay que cerrarlo con
  /// [cambiarEstado]. Lo usa «ya apareció» de un aviso de búsqueda, para que
  /// los datos de la persona no salgan si se encontró antes de tener red.
  Future<bool> retirarSosNoEnviado({
    required String autorId,
    required String id,
  }) => _db.transaction(() async {
    final item =
        await (_db.select(_db.outbox)..where(
              (o) =>
                  o.entidadId.equals(id) &
                  o.tipo.equals('sos') &
                  o.autorId.equals(autorId) &
                  o.estado.isIn(const ['pendiente', 'fallida']),
            ))
            .getSingleOrNull();
    if (item == null) return false;
    await (_db.delete(_db.outbox)..where((o) => o.seq.equals(item.seq))).go();
    await (_db.delete(
      _db.publicaciones,
    )..where((p) => p.clientId.equals(id) & p.pendiente.equals(true))).go();
    await (_db.delete(_db.reportesSos)..where((r) => r.id.equals(id))).go();
    return true;
  });

  /// Aval. Si ya hay uno pendiente del mismo usuario para la misma
  /// publicación, no se encola otro (el servidor también es idempotente).
  Future<String> avalar({
    required String autorId,
    required String publicacionId,
    required double lat,
    required double lng,
    String? comentario,
  }) async {
    final previo = await _accionAbierta('aval', autorId, publicacionId);
    if (previo != null) return previo.opId;
    return _encolarAccion('aval', autorId, publicacionId, {
      'p_lat': lat,
      'p_lng': lng,
      'p_comentario': comentario,
    });
  }

  Future<String> responder({
    required String autorId,
    required String publicacionId,
    required String tipo,
    String? texto,
  }) {
    if (!_tiposRespuesta.contains(tipo)) {
      throw ArgumentError.value(tipo, 'tipo');
    }
    if (texto != null && texto.length > 500) {
      throw ArgumentError('La respuesta admite hasta 500 caracteres');
    }
    return _encolarAccion('respuesta', autorId, publicacionId, {
      'tipo': tipo,
      'texto': texto,
    });
  }

  /// Cambio de estado: si ya hay uno pendiente, gana el último (se reemplaza).
  Future<String> cambiarEstado({
    required String autorId,
    required String publicacionId,
    required String estado,
  }) async {
    if (!_estados.contains(estado)) throw ArgumentError.value(estado, 'estado');
    await (_db.update(_db.publicaciones)..where(
          (p) => p.id.equals(publicacionId) | p.clientId.equals(publicacionId),
        ))
        .write(PublicacionesCompanion(estado: Value(estado)));
    final previo = await _accionAbierta('estado', autorId, publicacionId);
    if (previo != null) {
      await (_db.update(
        _db.accionesPendientes,
      )..where((a) => a.seq.equals(previo.seq))).write(
        AccionesPendientesCompanion(
          payload: Value(jsonEncode({'estado': estado})),
        ),
      );
      return previo.opId;
    }
    return _encolarAccion('estado', autorId, publicacionId, {'estado': estado});
  }

  /// Vuelve a poner en cola las operaciones marcadas como fallidas.
  Future<int> reintentarFallidas() async {
    final a =
        await (_db.update(
          _db.outbox,
        )..where((o) => o.estado.equals('fallida'))).write(
          const OutboxCompanion(
            estado: Value('pendiente'),
            intentos: Value(0),
            proximoIntentoEn: Value(null),
          ),
        );
    final b =
        await (_db.update(
          _db.accionesPendientes,
        )..where((o) => o.estado.equals('fallida'))).write(
          const AccionesPendientesCompanion(
            estado: Value('pendiente'),
            intentos: Value(0),
            proximoIntentoEn: Value(null),
          ),
        );
    return a + b;
  }

  Future<AccionPendiente?> _accionAbierta(
    String tipo,
    String autorId,
    String publicacionId,
  ) =>
      (_db.select(_db.accionesPendientes)
            ..where(
              (a) =>
                  a.tipo.equals(tipo) &
                  a.autorId.equals(autorId) &
                  a.publicacionId.equals(publicacionId) &
                  a.estado.equals('pendiente'),
            )
            ..limit(1))
          .getSingleOrNull();

  Future<String> _encolarAccion(
    String tipo,
    String autorId,
    String publicacionId,
    Map<String, dynamic> payload,
  ) async {
    final opId = _uuid.v4();
    await _db
        .into(_db.accionesPendientes)
        .insert(
          AccionesPendientesCompanion.insert(
            opId: opId,
            tipo: tipo,
            publicacionId: publicacionId,
            autorId: autorId,
            payload: jsonEncode(payload),
            creadoEn: _reloj(),
          ),
        );
    return opId;
  }
}
