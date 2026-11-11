import 'package:drift/drift.dart';

import '../../../core/db/ayni_database.dart';
import '../domain/cripto_mensajes.dart';
import '../domain/sobres.dart';

/// Máximo de sobres de vecinos que este teléfono lleva a la vez.
const int capacidadAjenos = 40;

/// Lo que dura la marca de «ya visto»: más que la vida de un sobre, para
/// que una copia que vuelve tarde (por otro vecino o por Supabase) no se
/// acepte dos veces.
const Duration ttlVisto = Duration(hours: 30);

/// Resumen de la bandeja por conversación.
class ResumenConversacion {
  const ResumenConversacion({
    required this.contacto,
    this.ultimo,
    this.noLeidos = 0,
  });
  final ContactoConfianzaFila contacto;
  final MensajeChatFila? ultimo;
  final int noLeidos;
}

/// Acceso a las tablas de «Mensajes sin internet» en la base cifrada.
class AlmacenMensajes {
  AlmacenMensajes(this.db);

  final AyniDatabase db;

  // ---- identidad ------------------------------------------------------------

  /// Las llaves de este teléfono; se crean la primera vez.
  Future<IdentidadMensajes> identidad(DateTime ahora) async {
    final fila = await (db.select(
      db.identidadMensajeria,
    )..where((t) => t.id.equals(1))).getSingleOrNull();
    if (fila != null) {
      return IdentidadMensajes.deBytes(fila.privadaAcuerdo, fila.privadaFirma);
    }
    final nueva = IdentidadMensajes.nueva();
    await db
        .into(db.identidadMensajeria)
        .insert(
          IdentidadMensajeriaCompanion.insert(
            id: const Value(1),
            privadaAcuerdo: nueva.privadaAcuerdo,
            privadaFirma: nueva.privadaFirma,
            creadoEn: ahora,
          ),
          mode: InsertMode.insertOrIgnore,
        );
    // Si otra llamada la creó a la vez, gana la que quedó guardada.
    final guardada = await (db.select(
      db.identidadMensajeria,
    )..where((t) => t.id.equals(1))).getSingle();
    return IdentidadMensajes.deBytes(
      guardada.privadaAcuerdo,
      guardada.privadaFirma,
    );
  }

  // ---- contactos --------------------------------------------------------------

  Future<ContactoConfianzaFila> guardarContacto({
    required LlavePublica llave,
    required String nombre,
    required String verificadoCon,
    required DateTime ahora,
  }) async {
    final fila = ContactosConfianzaCompanion.insert(
      huella: llave.huella,
      nombre: nombre,
      llave: llave.texto,
      etiqueta: llave.etiqueta,
      verificadoCon: verificadoCon,
      creadoEn: ahora,
    );
    await db.into(db.contactosConfianza).insertOnConflictUpdate(fila);
    return (await contacto(llave.huella))!;
  }

  Future<ContactoConfianzaFila?> contacto(String huella) => (db.select(
    db.contactosConfianza,
  )..where((t) => t.huella.equals(huella))).getSingleOrNull();

  Stream<ContactoConfianzaFila?> vigilarContacto(String huella) => (db.select(
    db.contactosConfianza,
  )..where((t) => t.huella.equals(huella))).watchSingleOrNull();

  Future<List<ContactoConfianzaFila>> contactos() => (db.select(
    db.contactosConfianza,
  )..orderBy([(t) => OrderingTerm.asc(t.nombre)])).get();

  Future<void> borrarContacto(String huella) => db.transaction(() async {
    await (db.delete(
      db.mensajesChat,
    )..where((t) => t.contacto.equals(huella))).go();
    await (db.delete(
      db.contactosConfianza,
    )..where((t) => t.huella.equals(huella))).go();
  });

  // ---- mensajes que se ven ----------------------------------------------------

  Future<void> guardarMensaje(MensajesChatCompanion m) =>
      db.into(db.mensajesChat).insert(m, mode: InsertMode.insertOrIgnore);

  Future<MensajeChatFila?> mensaje(String id) => (db.select(
    db.mensajesChat,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Stream<MensajeChatFila?> vigilarMensaje(String id) => (db.select(
    db.mensajesChat,
  )..where((t) => t.id.equals(id))).watchSingleOrNull();

  Future<void> actualizarMensaje(String id, MensajesChatCompanion c) =>
      (db.update(db.mensajesChat)..where((t) => t.id.equals(id))).write(c);

  Stream<List<MensajeChatFila>> vigilarConversacion(String huella) =>
      (db.select(db.mensajesChat)
            ..where(
              (t) => t.canal.equals('privado') & t.contacto.equals(huella),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.creadoEn)]))
          .watch();

  Stream<List<MensajeChatFila>> vigilarBarrio() =>
      (db.select(db.mensajesChat)
            ..where((t) => t.canal.equals('barrio'))
            ..orderBy([(t) => OrderingTerm.asc(t.creadoEn)]))
          .watch();

  Future<List<MensajeChatFila>> barrioVigente(DateTime ahora) =>
      (db.select(db.mensajesChat)..where(
            (t) =>
                t.canal.equals('barrio') &
                t.firmado.isNotNull() &
                t.expiraEn.isBiggerThanValue(ahora) &
                t.saltos.isSmallerThanValue(maxSaltosBarrio),
          ))
          .get();

  Future<void> marcarLeidos({String? huella, bool barrio = false}) =>
      (db.update(db.mensajesChat)..where(
            (t) =>
                t.direccion.equals('entrante') &
                t.leido.equals(false) &
                (barrio
                    ? t.canal.equals('barrio')
                    : t.canal.equals('privado') & t.contacto.equals(huella!)),
          ))
          .write(const MensajesChatCompanion(leido: Value(true)));

  /// Una fila por contacto con su último mensaje, los más recientes arriba.
  Stream<List<ResumenConversacion>> vigilarBandeja() =>
      vigilarCambios().asyncMap((_) => _bandeja());

  Future<List<ResumenConversacion>> _bandeja() async {
    final contactos = await db.select(db.contactosConfianza).get();
    {
      final out = <ResumenConversacion>[];
      for (final c in contactos) {
        final ultimo =
            await (db.select(db.mensajesChat)
                  ..where(
                    (t) =>
                        t.canal.equals('privado') & t.contacto.equals(c.huella),
                  )
                  ..orderBy([(t) => OrderingTerm.desc(t.creadoEn)])
                  ..limit(1))
                .getSingleOrNull();
        final n = await _contar(
          'select count(*) as n from mensajes_chat where canal = ? '
          "and contacto = ? and direccion = 'entrante' and leido = 0",
          ['privado', c.huella],
        );
        out.add(ResumenConversacion(contacto: c, ultimo: ultimo, noLeidos: n));
      }
      out.sort((a, b) {
        final ta = a.ultimo?.creadoEn ?? a.contacto.creadoEn;
        final tb = b.ultimo?.creadoEn ?? b.contacto.creadoEn;
        return tb.compareTo(ta);
      });
      return out;
    }
  }

  /// Cambia cuando cambian los mensajes: la bandeja se vuelve a armar.
  Stream<void> vigilarCambios() => db
      .customSelect(
        'select count(*) as n, max(creado_en) as m, sum(leido) as l, '
        'group_concat(estado) as e, '
        '(select count(*) from contactos_confianza) as c from mensajes_chat',
        readsFrom: {db.mensajesChat, db.contactosConfianza},
      )
      .watchSingle()
      .map((_) {});

  Stream<int> vigilarNoLeidosBarrio() => db
      .customSelect(
        "select count(*) as n from mensajes_chat where canal = 'barrio' "
        "and direccion = 'entrante' and leido = 0",
        readsFrom: {db.mensajesChat},
      )
      .watchSingle()
      .map((r) => r.read<int>('n'));

  Future<int> _contar(String sql, List<Object> args) async {
    final r = await db
        .customSelect(sql, variables: [for (final a in args) _var(a)])
        .getSingle();
    return r.read<int>('n');
  }

  static Variable<Object> _var(Object a) => switch (a) {
    final String s => Variable<String>(s),
    final int i => Variable<int>(i),
    final bool b => Variable<bool>(b),
    final DateTime d => Variable<DateTime>(d),
    _ => throw ArgumentError(a),
  };

  Future<void> borrarMensaje(String id) => db.transaction(() async {
    await (db.delete(db.mensajesChat)..where((t) => t.id.equals(id))).go();
    await (db.delete(db.sobresTransito)..where((t) => t.id.equals(id))).go();
  });

  // ---- sobres en tránsito ------------------------------------------------------

  Future<void> guardarSobre({
    required SobreSellado sobre,
    required int copias,
    required bool propio,
    required DateTime ahora,
    String? recibidoDe,
  }) => db
      .into(db.sobresTransito)
      .insert(
        SobresTransitoCompanion.insert(
          id: sobre.id,
          para: sobre.para,
          sobre: sobre.texto,
          expiraEn: sobre.expira,
          copias: copias,
          propio: propio,
          recibidoDe: Value(recibidoDe),
          guardadoEn: ahora,
        ),
        mode: InsertMode.insertOrIgnore,
      );

  Future<SobreTransitoFila?> sobre(String id) => (db.select(
    db.sobresTransito,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Stream<SobreTransitoFila?> vigilarSobre(String id) => (db.select(
    db.sobresTransito,
  )..where((t) => t.id.equals(id))).watchSingleOrNull();

  Future<List<SobreTransitoFila>> sobresVigentes(DateTime ahora) =>
      (db.select(db.sobresTransito)
            ..where((t) => t.expiraEn.isBiggerThanValue(ahora))
            ..orderBy([(t) => OrderingTerm.asc(t.guardadoEn)]))
          .get();

  Future<void> fijarCopias(String id, int copias) =>
      (db.update(db.sobresTransito)..where((t) => t.id.equals(id))).write(
        SobresTransitoCompanion(copias: Value(copias)),
      );

  Future<void> quitarSobre(String id) =>
      (db.delete(db.sobresTransito)..where((t) => t.id.equals(id))).go();

  Future<List<SobreTransitoFila>> porSubir(
    DateTime ahora, {
    required bool ajenos,
  }) =>
      (db.select(db.sobresTransito)..where(
            (t) =>
                t.subido.equals(false) &
                t.propio.equals(!ajenos) &
                t.expiraEn.isBiggerThanValue(ahora),
          ))
          .get();

  Future<void> marcarSubidos(List<String> ids) =>
      (db.update(db.sobresTransito)..where((t) => t.id.isIn(ids))).write(
        const SobresTransitoCompanion(subido: Value(true)),
      );

  /// Si hay más de [capacidadAjenos] sobres de vecinos, se sueltan los que
  /// llevan más tiempo guardados.
  Future<void> recortarAjenos() async {
    final ajenos =
        await (db.select(db.sobresTransito)
              ..where((t) => t.propio.equals(false))
              ..orderBy([(t) => OrderingTerm.desc(t.guardadoEn)]))
            .get();
    if (ajenos.length <= capacidadAjenos) return;
    final sobran = [for (final s in ajenos.skip(capacidadAjenos)) s.id];
    await (db.delete(db.sobresTransito)..where((t) => t.id.isIn(sobran))).go();
  }

  Future<void> borrarAjenos() =>
      (db.delete(db.sobresTransito)..where((t) => t.propio.equals(false))).go();

  /// «Hoy llevas 3 mensajes sellados de 2 vecinos.»
  Stream<({int sobres, int vecinos})> vigilarCarga() => db
      .customSelect(
        'select count(*) as n, count(distinct recibido_de) as v '
        'from sobres_transito where propio = 0',
        readsFrom: {db.sobresTransito},
      )
      .watchSingle()
      .map((r) => (sobres: r.read<int>('n'), vecinos: r.read<int>('v')));

  // ---- vistos y entregas ------------------------------------------------------

  Future<bool> visto(String id) async =>
      await (db.select(
        db.mensajesVistos,
      )..where((t) => t.id.equals(id))).getSingleOrNull() !=
      null;

  Future<void> marcarVisto(String id, DateTime ahora) => db
      .into(db.mensajesVistos)
      .insertOnConflictUpdate(
        MensajesVistosCompanion.insert(id: id, expiraEn: ahora.add(ttlVisto)),
      );

  Future<void> registrarEntrega(
    String itemId,
    String dispositivo,
    String rol,
    DateTime ahora,
  ) => db
      .into(db.entregasMensajes)
      .insertOnConflictUpdate(
        EntregasMensajesCompanion.insert(
          itemId: itemId,
          dispositivo: dispositivo,
          rol: rol,
          en: ahora,
        ),
      );

  Stream<int> vigilarEntregas(String itemId, String rol) => db
      .customSelect(
        'select count(*) as n from entregas_mensajes '
        'where item_id = ? and rol = ?',
        variables: [Variable<String>(itemId), Variable<String>(rol)],
        readsFrom: {db.entregasMensajes},
      )
      .watchSingle()
      .map((r) => r.read<int>('n'));

  Future<int> contarEntregasDesde(String rol, DateTime desde) => _contar(
    'select count(*) as n from entregas_mensajes where rol = ? and en >= ?',
    [rol, desde],
  );

  /// Borra lo caducado: sobres, vistos, mensajes del barrio y entregas
  /// viejas. Los mensajes propios que no llegaron quedan como «caducado».
  Future<void> purgar(DateTime ahora) => db.transaction(() async {
    await (db.delete(
      db.sobresTransito,
    )..where((t) => t.expiraEn.isSmallerOrEqualValue(ahora))).go();
    await (db.delete(
      db.mensajesVistos,
    )..where((t) => t.expiraEn.isSmallerOrEqualValue(ahora))).go();
    await (db.delete(db.mensajesChat)..where(
          (t) =>
              t.canal.equals('barrio') &
              t.expiraEn.isSmallerOrEqualValue(ahora),
        ))
        .go();
    await (db.delete(
      db.entregasMensajes,
    )..where((t) => t.en.isSmallerOrEqualValue(ahora.subtract(ttlVisto)))).go();
    await (db.update(db.mensajesChat)..where(
          (t) =>
              t.canal.equals('privado') &
              t.direccion.equals('saliente') &
              t.estado.isIn(const ['guardado', 'en_camino']) &
              t.expiraEn.isSmallerOrEqualValue(ahora),
        ))
        .write(const MensajesChatCompanion(estado: Value('caducado')));
  });

  // ---- ajustes ----------------------------------------------------------------

  Future<bool> ajuste(DatoSync dato, {required bool porDefecto}) async {
    final v = await db.leerEstado(dato);
    return v == null ? porDefecto : v == '1';
  }

  Future<void> fijarAjuste(DatoSync dato, bool valor, DateTime ahora) =>
      db.guardarEstado(dato, valor ? '1' : '0', ahora);

  Stream<bool> vigilarAjuste(DatoSync dato, {required bool porDefecto}) =>
      (db.select(db.syncEstado)..where((t) => t.nombre.equals(dato.name)))
          .watchSingleOrNull()
          .map((f) => f == null ? porDefecto : f.valor == '1');
}
