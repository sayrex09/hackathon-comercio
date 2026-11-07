import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';

import '../db/ayni_database.dart';
import 'protocolo_nearby.dart';

/// Estados de entrega de un mensaje saliente a UN teléfono directo.
abstract final class EstadoEntrega {
  /// Hay que enviarlo cuando ese teléfono esté conectado.
  static const pendiente = 'pendiente';

  /// Nearby informó que los bytes llegaron; falta el ACK de la app.
  static const enviado = 'enviado';

  /// La app Ayni del otro teléfono lo validó y guardó (ACK).
  static const confirmado = 'confirmado';

  /// El otro teléfono respondió que no lo guardó (inválido o caducado).
  static const rechazado = 'rechazado';
}

/// Límites defensivos para lo que llega de teléfonos ajenos.
const int maxEntrantesGuardados = 200;
const int maxIntentosPorTelefono = 5;

/// Acceso a las tablas Nearby de la base cifrada. Toda la persistencia del
/// módulo pasa por aquí (el servicio no escribe SQL).
class AlmacenNearby {
  AlmacenNearby(this.db, {Random? azar}) : _azar = azar ?? Random.secure();

  final AyniDatabase db;
  final Random _azar;

  /// Id aleatorio y estable de este teléfono para Nearby (se crea la primera
  /// vez). No deriva del usuario ni del hardware.
  Future<String> idDispositivo(DateTime ahora) async {
    final previo = await db.leerEstado(DatoSync.idDispositivoNearby);
    if (previo != null && esIdDispositivo(previo)) return previo;
    final hex = List.generate(
      16,
      (_) => _azar.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    await db.guardarEstado(DatoSync.idDispositivoNearby, hex, ahora);
    return hex;
  }

  // ---- salientes ---------------------------------------------------------

  /// Registra la AUTORIZACIÓN del autor para compartir su SOS con teléfonos
  /// cercanos. Idempotente por reporte: devuelve el mensaje ya existente si
  /// lo hay y sigue vigente.
  Future<MensajeNearbyFila> autorizarSos({
    required ReporteSosLocal sos,
    required String idMensaje,
    required String origen,
    required DateTime ahora,
    String? descripcion,
  }) async {
    final previo =
        await (db.select(db.mensajesNearby)..where(
              (t) =>
                  t.reporteSosId.equals(sos.id) &
                  t.direccion.equals('saliente') &
                  t.expiraEn.isBiggerThanValue(ahora),
            ))
            .getSingleOrNull();
    if (previo != null) return previo;
    final datos = DatosSos(
      categoria: sos.categoria,
      urgencia: sos.urgencia,
      descripcion: limpiarDescripcion(descripcion),
      lat: sos.lat,
      lng: sos.lng,
      emergenciaId: sos.emergenciaId,
    );
    final fila = MensajeNearbyFila(
      id: idMensaje,
      direccion: 'saliente',
      tipo: TipoMensaje.sos.codigo,
      dispositivoOrigen: origen,
      datos: jsonEncode(datos.aJson()),
      reporteSosId: sos.id,
      creadoEn: ahora,
      expiraEn: ahora.add(ttlSos),
      recibidoEn: null,
    );
    await db.into(db.mensajesNearby).insert(fila);
    return fila;
  }

  /// Retira la autorización: deja de ofrecerse a teléfonos nuevos.
  Future<void> retirarSos(String idMensaje) => db.transaction(() async {
    await (db.delete(
      db.entregasNearby,
    )..where((t) => t.mensajeId.equals(idMensaje))).go();
    await (db.delete(db.mensajesNearby)..where(
          (t) => t.id.equals(idMensaje) & t.direccion.equals('saliente'),
        ))
        .go();
  });

  /// Salientes vigentes que [dispositivo] aún no confirmó ni rechazó, y con
  /// intentos disponibles.
  Future<List<MensajeNearbyFila>> pendientesPara(
    String dispositivo,
    DateTime ahora,
  ) async {
    final q =
        db.select(db.mensajesNearby).join([
            leftOuterJoin(
              db.entregasNearby,
              db.entregasNearby.mensajeId.equalsExp(db.mensajesNearby.id) &
                  db.entregasNearby.dispositivo.equals(dispositivo),
            ),
          ])
          ..where(
            db.mensajesNearby.direccion.equals('saliente') &
                db.mensajesNearby.expiraEn.isBiggerThanValue(ahora) &
                (db.entregasNearby.estado.isNull() |
                    (db.entregasNearby.estado.isIn([
                          EstadoEntrega.pendiente,
                          EstadoEntrega.enviado,
                        ]) &
                        db.entregasNearby.intentos.isSmallerThanValue(
                          maxIntentosPorTelefono,
                        ))),
          )
          ..orderBy([OrderingTerm.asc(db.mensajesNearby.creadoEn)]);
    final filas = await q.get();
    return [for (final f in filas) f.readTable(db.mensajesNearby)];
  }

  Future<void> marcarEntrega(
    String mensajeId,
    String dispositivo,
    String estado,
    DateTime ahora, {
    bool sumarIntento = false,
  }) => db.transaction(() async {
    final previo =
        await (db.select(db.entregasNearby)..where(
              (t) =>
                  t.mensajeId.equals(mensajeId) &
                  t.dispositivo.equals(dispositivo),
            ))
            .getSingleOrNull();
    // Un ACK posterior nunca se degrada por un informe de transporte tardío.
    if (previo != null &&
        (previo.estado == EstadoEntrega.confirmado ||
            previo.estado == EstadoEntrega.rechazado) &&
        (estado == EstadoEntrega.enviado ||
            estado == EstadoEntrega.pendiente)) {
      return;
    }
    await db
        .into(db.entregasNearby)
        .insertOnConflictUpdate(
          EntregaNearbyFila(
            mensajeId: mensajeId,
            dispositivo: dispositivo,
            estado: estado,
            intentos: (previo?.intentos ?? 0) + (sumarIntento ? 1 : 0),
            actualizadoEn: ahora,
          ),
        );
  });

  /// ¿Es un mensaje saliente nuestro? (para aceptar solo ACKs legítimos).
  Future<bool> esSaliente(String mensajeId) async =>
      await (db.select(db.mensajesNearby)..where(
            (t) => t.id.equals(mensajeId) & t.direccion.equals('saliente'),
          ))
          .getSingleOrNull() !=
      null;

  // ---- entrantes ---------------------------------------------------------

  /// Guarda un SOS recibido ya validado. Devuelve [ResultadoAck.duplicado] si
  /// el id ya existía (incluido uno propio que vuelve).
  Future<ResultadoAck> guardarEntrante(
    MensajeNearby m,
    DateTime ahora,
  ) => db.transaction(() async {
    final existe = await (db.select(
      db.mensajesNearby,
    )..where((t) => t.id.equals(m.id))).getSingleOrNull();
    if (existe != null) return ResultadoAck.duplicado;
    final n = await db
        .customSelect(
          "select count(*) as n from mensajes_nearby where direccion = 'entrante'",
          readsFrom: {db.mensajesNearby},
        )
        .getSingle();
    if (n.read<int>('n') >= maxEntrantesGuardados) {
      // Se descarta el más antiguo: un teléfono que inunda no bloquea alertas
      // nuevas, pero tampoco hace crecer la base sin límite.
      await db.customStatement(
        "delete from mensajes_nearby where id = (select id from "
        "mensajes_nearby where direccion = 'entrante' order by recibido_en "
        'asc limit 1)',
      );
    }
    await db
        .into(db.mensajesNearby)
        .insert(
          MensajeNearbyFila(
            id: m.id,
            direccion: 'entrante',
            tipo: m.tipo.codigo,
            dispositivoOrigen: m.origen,
            datos: jsonEncode(m.datos),
            reporteSosId: null,
            creadoEn: m.creadoEn,
            expiraEn: m.expiraEn,
            recibidoEn: ahora,
          ),
        );
    return ResultadoAck.guardado;
  });

  // ---- vistas y limpieza -------------------------------------------------

  Stream<List<MensajeNearbyFila>> vigilarEntrantes(DateTime Function() ahora) =>
      (db.select(db.mensajesNearby)
            ..where((t) => t.direccion.equals('entrante'))
            ..orderBy([(t) => OrderingTerm.desc(t.recibidoEn)]))
          .watch()
          .map((l) => [...l.where((m) => m.expiraEn.isAfter(ahora()))]);

  /// Salientes con su estado por teléfono.
  Stream<List<SalienteConEntregas>> vigilarSalientes() {
    final q = db.select(db.mensajesNearby).join([
      leftOuterJoin(
        db.entregasNearby,
        db.entregasNearby.mensajeId.equalsExp(db.mensajesNearby.id),
      ),
    ])..where(db.mensajesNearby.direccion.equals('saliente'));
    return q.watch().map((filas) {
      final por = <String, SalienteConEntregas>{};
      for (final f in filas) {
        final m = f.readTable(db.mensajesNearby);
        final e = f.readTableOrNull(db.entregasNearby);
        final s = por.putIfAbsent(m.id, () => SalienteConEntregas(m, []));
        if (e != null) s.entregas.add(e);
      }
      return por.values.toList()
        ..sort((a, b) => b.mensaje.creadoEn.compareTo(a.mensaje.creadoEn));
    });
  }

  /// Borra mensajes caducados y sus entregas.
  Future<int> purgarCaducados(DateTime ahora) => db.transaction(() async {
    final ids =
        await (db.selectOnly(db.mensajesNearby)
              ..addColumns([db.mensajesNearby.id])
              ..where(db.mensajesNearby.expiraEn.isSmallerOrEqualValue(ahora)))
            .map((r) => r.read(db.mensajesNearby.id)!)
            .get();
    if (ids.isEmpty) return 0;
    await (db.delete(
      db.entregasNearby,
    )..where((t) => t.mensajeId.isIn(ids))).go();
    return (db.delete(
      db.mensajesNearby,
    )..where((t) => t.expiraEn.isSmallerOrEqualValue(ahora))).go();
  });
}

class SalienteConEntregas {
  SalienteConEntregas(this.mensaje, this.entregas);
  final MensajeNearbyFila mensaje;
  final List<EntregaNearbyFila> entregas;

  int get confirmados =>
      entregas.where((e) => e.estado == EstadoEntrega.confirmado).length;
}
