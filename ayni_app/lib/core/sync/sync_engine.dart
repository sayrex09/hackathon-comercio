import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';

import '../db/ayni_database.dart';
import '../errores/texto_error.dart';
import 'api_remota.dart';
import 'modo.dart';

/// Parámetros de reintento (inyectables en tests).
class PoliticaReintentos {
  const PoliticaReintentos({
    this.base = const Duration(seconds: 5),
    this.maximo = const Duration(minutes: 15),
    this.maxIntentosTransitorios = 8,
    this.jitter = 0.2,
  });

  final Duration base;
  final Duration maximo;

  /// Tras este número de errores TEMPORALES del servidor la operación queda
  /// "fallida" (visible, reintentable a mano). Los errores de RED no cuentan:
  /// una operación nunca se descarta por estar sin conexión.
  final int maxIntentosTransitorios;

  /// ±20 % aleatorio para que muchos teléfonos que recuperan la red a la vez
  /// (típico tras un sismo) no reintenten todos en el mismo segundo.
  final double jitter;

  Duration esperaTras(int intentos, Random azar) {
    final exp = base * pow(2, max(0, intentos - 1)).toInt();
    final tope = exp > maximo ? maximo : exp;
    final factor = 1 + (azar.nextDouble() * 2 - 1) * jitter;
    return tope * factor;
  }
}

class ResultadoSync {
  const ResultadoSync({
    required this.conectividad,
    this.enviadas = 0,
    this.fallidas = 0,
    this.aplazadas = 0,
    this.descargadas = 0,
    this.omitida = false,
  });

  final Conectividad conectividad;
  final int enviadas;
  final int fallidas;
  final int aplazadas;
  final int descargadas;

  /// No se intentó nada (ya había una sincronización en curso cuyo resultado
  /// se devuelve, o no hay red).
  final bool omitida;

  @override
  String toString() =>
      'ResultadoSync(${conectividad.name}, enviadas: $enviadas, '
      'fallidas: $fallidas, aplazadas: $aplazadas, descargadas: $descargadas)';
}

/// Motor offline-first.
///
/// Garantías contra duplicados (de fuera hacia dentro):
/// 1. *Single-flight*: llamadas concurrentes a [sincronizar] comparten la
///    misma ejecución.
/// 2. Cada operación se marca `enviando` antes de salir; al arrancar, las que
///    quedaron así por un cierre brusco vuelven a `pendiente` y se reenvían.
/// 3. El reenvío es seguro porque el servidor es idempotente: `publicar` por
///    `client_id`, `avalar` por (publicación, usuario), `respuestas` por `id`.
/// 4. Lo descargado se fusiona por `client_id`: la copia del servidor de una
///    publicación propia reemplaza a la local, no se suma.
class SyncEngine {
  SyncEngine({
    required this._db,
    required this._api,
    this._politica = const PoliticaReintentos(),
    DateTime Function()? reloj,
    Random? azar,
    this.radioDescargaM = 5000,
  }) : _reloj = reloj ?? DateTime.now,
       _azar = azar ?? Random();

  final AyniDatabase _db;
  final ApiRemota _api;
  final PoliticaReintentos _politica;
  final DateTime Function() _reloj;
  final Random _azar;
  final int radioDescargaM;

  final _cambios = StreamController<ModoOperacion>.broadcast();
  ModoOperacion _modo = const ModoOperacion();
  Future<ResultadoSync>? _enCurso;
  bool _hayRedSegunSistema = true;
  bool _cerrado = false;
  final _tareasEnLinea = <Future<void> Function()>[];

  /// Tarea que corre en cada sincronización con Supabase en línea, DESPUÉS
  /// de vaciar la cola (los SOS salen primero) y antes de descargar. Hoy:
  /// los sobres sellados de «Mensajes sin internet». Sus errores no cortan
  /// la sincronización.
  void registrarTareaEnLinea(Future<void> Function() tarea) =>
      _tareasEnLinea.add(tarea);

  ModoOperacion get modo => _modo;
  Stream<ModoOperacion> get cambios => _cambios.stream;

  /// Carga el último estado conocido y recupera operaciones interrumpidas.
  Future<void> iniciar() async {
    final emergencia = await _db.leerEstado(DatoSync.emergencia);
    final confirmada = await _db.leerEstado(DatoSync.emergenciaConsultadaEn);
    final contacto = await _db.leerEstado(DatoSync.ultimoContacto);
    await (_db.update(_db.outbox)..where((o) => o.estado.equals('enviando')))
        .write(const OutboxCompanion(estado: Value('pendiente')));
    await (_db.update(_db.accionesPendientes)
          ..where((o) => o.estado.equals('enviando')))
        .write(const AccionesPendientesCompanion(estado: Value('pendiente')));
    _emitir(
      _modo.copiar(
        emergencia: () =>
            emergencia == null ? null : Emergencia.desdeJson(emergencia),
        emergenciaConfirmadaEn: () =>
            confirmada == null ? null : DateTime.parse(confirmada),
        ultimoContacto: contacto == null ? null : DateTime.parse(contacto),
      ),
    );
  }

  Future<void> fijarUbicacion(Ubicacion u) =>
      _db.guardarEstado(DatoSync.ubicacionRef, u.aJson(), _reloj());

  /// Aviso del sistema operativo (connectivity_plus). Es solo una pista:
  /// "hay red" no implica que Supabase responda; eso lo decide [sincronizar].
  void notificarRedDelSistema({required bool hayRed}) {
    _hayRedSegunSistema = hayRed;
    if (!hayRed) {
      _emitir(_modo.copiar(conectividad: Conectividad.sinRed));
    } else {
      unawaited(sincronizar());
    }
  }

  /// Sincroniza: comprueba Supabase, envía la cola y descarga la zona.
  /// [forzar] ignora las esperas de reintento (botón "reintentar ahora").
  Future<ResultadoSync> sincronizar({bool forzar = false}) {
    final actual = _enCurso;
    if (actual != null) return actual;
    final f = _ejecutar(forzar: forzar).whenComplete(() => _enCurso = null);
    _enCurso = f;
    return f;
  }

  Future<void> cerrar() async {
    _cerrado = true;
    await _enCurso;
    await _cambios.close();
  }

  // -------------------------------------------------------------------------

  Future<ResultadoSync> _ejecutar({required bool forzar}) async {
    if (!_hayRedSegunSistema) {
      _emitir(_modo.copiar(conectividad: Conectividad.sinRed));
      return const ResultadoSync(
        conectividad: Conectividad.sinRed,
        omitida: true,
      );
    }
    _emitir(_modo.copiar(sincronizando: true));
    try {
      if (!await _comprobarServidor()) {
        return const ResultadoSync(
          conectividad: Conectividad.servidorInalcanzable,
          omitida: true,
        );
      }
      final envio = await _enviarCola(forzar: forzar);
      var descargadas = 0;
      if (envio.conectividad == Conectividad.enLinea) {
        for (final tarea in [..._tareasEnLinea]) {
          try {
            await tarea();
          } catch (_) {
            // Se reintenta en la próxima sincronización.
          }
        }
        descargadas = await _descargar();
        await _db.guardarEstado(
          DatoSync.ultimaSync,
          _reloj().toUtc().toIso8601String(),
          _reloj(),
        );
      }
      return ResultadoSync(
        conectividad: _modo.conectividad,
        enviadas: envio.enviadas,
        fallidas: envio.fallidas,
        aplazadas: envio.aplazadas,
        descargadas: descargadas,
      );
    } finally {
      _emitir(_modo.copiar(sincronizando: false));
    }
  }

  Future<bool> _comprobarServidor() async {
    bool ok;
    try {
      ok = await _api.disponible();
    } catch (_) {
      ok = false;
    }
    if (!ok) {
      _emitir(_modo.copiar(conectividad: Conectividad.servidorInalcanzable));
      return false;
    }
    final ahora = _reloj();
    await _db.guardarEstado(
      DatoSync.ultimoContacto,
      ahora.toUtc().toIso8601String(),
      ahora,
    );
    _emitir(
      _modo.copiar(conectividad: Conectividad.enLinea, ultimoContacto: ahora),
    );
    return true;
  }

  Future<ResultadoSync> _enviarCola({required bool forzar}) async {
    final uid = _api.usuarioActual;
    var enviadas = 0, fallidas = 0, aplazadas = 0;
    if (uid == null) {
      return const ResultadoSync(conectividad: Conectividad.enLinea);
    }
    final ahora = _reloj();
    bool listo(DateTime? proximo) =>
        forzar || proximo == null || !proximo.isAfter(ahora);

    // 1) creaciones: primero los SOS, luego el resto en orden de creación.
    //    Son independientes entre sí; si la red se corta a mitad, que lo
    //    que alcanzó a salir sea lo urgente.
    final items =
        await (_db.select(_db.outbox)
              ..where(
                (o) => o.estado.equals('pendiente') & o.autorId.equals(uid),
              )
              ..orderBy([
                (o) => OrderingTerm.asc(
                  const CustomExpression<int>(
                    "CASE tipo WHEN 'sos' THEN 0 ELSE 1 END",
                  ),
                ),
                (o) => OrderingTerm.asc(o.seq),
              ]))
            .get();
    for (final item in items) {
      if (_cerrado) break;
      if (!listo(item.proximoIntentoEn)) {
        aplazadas++;
        continue;
      }
      final r = await _enviarOutbox(item);
      if (r == _Desenlace.ok) enviadas++;
      if (r == _Desenlace.fallida) fallidas++;
      if (r == _Desenlace.aplazada) aplazadas++;
      if (r == _Desenlace.sinRed) return _cortado(enviadas, fallidas);
    }

    // 2) acciones sobre publicaciones (pueden depender de las anteriores).
    final acciones =
        await (_db.select(_db.accionesPendientes)
              ..where(
                (a) => a.estado.equals('pendiente') & a.autorId.equals(uid),
              )
              ..orderBy([(a) => OrderingTerm.asc(a.seq)]))
            .get();
    for (final a in acciones) {
      if (_cerrado) break;
      if (!listo(a.proximoIntentoEn)) {
        aplazadas++;
        continue;
      }
      final r = await _enviarAccion(a);
      if (r == _Desenlace.ok) enviadas++;
      if (r == _Desenlace.fallida) fallidas++;
      if (r == _Desenlace.aplazada) aplazadas++;
      if (r == _Desenlace.sinRed) return _cortado(enviadas, fallidas);
    }
    return ResultadoSync(
      conectividad: Conectividad.enLinea,
      enviadas: enviadas,
      fallidas: fallidas,
      aplazadas: aplazadas,
    );
  }

  ResultadoSync _cortado(int enviadas, int fallidas) {
    _emitir(_modo.copiar(conectividad: Conectividad.servidorInalcanzable));
    return ResultadoSync(
      conectividad: Conectividad.servidorInalcanzable,
      enviadas: enviadas,
      fallidas: fallidas,
    );
  }

  Future<_Desenlace> _enviarOutbox(OutboxItem item) async {
    await (_db.update(_db.outbox)..where((o) => o.seq.equals(item.seq))).write(
      const OutboxCompanion(estado: Value('enviando')),
    );
    try {
      final params = jsonDecode(item.payload) as Map<String, dynamic>;
      final fila = await _api.publicar(params);
      final idServidor = fila['id'] as String;
      final ahora = _reloj();
      await _db.transaction(() async {
        await (_db.delete(
          _db.outbox,
        )..where((o) => o.seq.equals(item.seq))).go();
        await (_db.update(
          _db.publicaciones,
        )..where((p) => p.clientId.equals(item.entidadId))).write(
          PublicacionesCompanion(
            id: Value(idServidor),
            pendiente: const Value(false),
            sincronizadoEn: Value(ahora),
          ),
        );
        // Acciones encoladas sobre esta publicación cuando aún no tenía id.
        await (_db.update(
          _db.accionesPendientes,
        )..where((a) => a.publicacionId.equals(item.entidadId))).write(
          AccionesPendientesCompanion(publicacionId: Value(idServidor)),
        );
        if (item.tipo == 'sos') {
          await (_db.update(
            _db.reportesSos,
          )..where((s) => s.id.equals(item.entidadId))).write(
            ReportesSosCompanion(
              estado: const Value('enviado'),
              publicacionId: Value(idServidor),
              enviadoEn: Value(ahora),
            ),
          );
        }
      });
      return _Desenlace.ok;
    } catch (e) {
      return _registrarFallo(
        e,
        item.intentos,
        (c) => (_db.update(
          _db.outbox,
        )..where((o) => o.seq.equals(item.seq))).write(c.aOutbox()),
        alFallar: item.tipo == 'sos'
            ? () =>
                  (_db.update(
                    _db.reportesSos,
                  )..where((s) => s.id.equals(item.entidadId))).write(
                    const ReportesSosCompanion(estado: Value('fallido')),
                  )
            : null,
      );
    }
  }

  Future<_Desenlace> _enviarAccion(AccionPendiente a) async {
    // Si la publicación destino es propia y aún no se envió, esperar.
    final destino =
        await (_db.select(_db.publicaciones)..where(
              (p) =>
                  p.clientId.equals(a.publicacionId) & p.pendiente.equals(true),
            ))
            .getSingleOrNull();
    if (destino != null) return _Desenlace.aplazada;

    await (_db.update(_db.accionesPendientes)
          ..where((x) => x.seq.equals(a.seq)))
        .write(const AccionesPendientesCompanion(estado: Value('enviando')));
    try {
      final p = jsonDecode(a.payload) as Map<String, dynamic>;
      switch (a.tipo) {
        case 'aval':
          await _api.avalar({'p_publicacion_id': a.publicacionId, ...p});
        case 'respuesta':
          await _api.responder(
            id: a.opId,
            publicacionId: a.publicacionId,
            tipo: p['tipo'] as String,
            texto: p['texto'] as String?,
          );
        case 'estado':
          await _api.cambiarEstado(
            publicacionId: a.publicacionId,
            estado: p['estado'] as String,
          );
        default:
          throw ErrorRemoto(ClaseError.permanente, 'Acción desconocida');
      }
      await _marcarAccionHecha(a);
      return _Desenlace.ok;
    } catch (e) {
      final clase = _clasificar(e);
      if (clase == ClaseError.yaAplicada) {
        await _marcarAccionHecha(a);
        return _Desenlace.ok;
      }
      return _registrarFallo(
        e,
        a.intentos,
        (c) => (_db.update(
          _db.accionesPendientes,
        )..where((x) => x.seq.equals(a.seq))).write(c.aAccion()),
      );
    }
  }

  Future<void> _marcarAccionHecha(AccionPendiente a) async {
    await (_db.delete(
      _db.accionesPendientes,
    )..where((x) => x.seq.equals(a.seq))).go();
    if (a.tipo == 'aval') {
      await (_db.update(_db.publicaciones)
            ..where((p) => p.id.equals(a.publicacionId)))
          .write(const PublicacionesCompanion(avaladoPorMi: Value(true)));
    }
  }

  ClaseError _clasificar(Object e) => switch (e) {
    ErrorRemoto(:final clase) => clase,
    _ => clasificarErrorDeRed(e) ?? ClaseError.transitorio,
  };

  Future<_Desenlace> _registrarFallo(
    Object e,
    int intentosPrevios,
    Future<void> Function(_CambioFallo) escribir, {
    Future<void> Function()? alFallar,
  }) async {
    final clase = _clasificar(e);
    // Se muestra en «Pendientes»: nunca el toString() técnico en inglés.
    final mensaje = textoDeError(
      e,
      generico: clase == ClaseError.permanente
          ? 'El servidor no aceptó este envío.'
          : 'No se pudo enviar todavía; se volverá a intentar.',
    );
    final ahora = _reloj();
    switch (clase) {
      case ClaseError.yaAplicada:
      // Solo llega aquí desde outbox; `publicar` nunca devuelve 23505 porque
      // usa on conflict. Se trata como temporal por prudencia.
      case ClaseError.transitorio:
        final intentos = intentosPrevios + 1;
        if (intentos >= _politica.maxIntentosTransitorios) {
          await escribir(_CambioFallo('fallida', intentos, null, mensaje));
          await alFallar?.call();
          return _Desenlace.fallida;
        }
        await escribir(
          _CambioFallo(
            'pendiente',
            intentos,
            ahora.add(_politica.esperaTras(intentos, _azar)),
            mensaje,
          ),
        );
        return _Desenlace.aplazada;
      case ClaseError.red:
        // No cuenta como intento: la operación no tiene la culpa.
        await escribir(
          _CambioFallo('pendiente', intentosPrevios, null, mensaje),
        );
        return _Desenlace.sinRed;
      case ClaseError.permanente:
        await escribir(
          _CambioFallo('fallida', intentosPrevios + 1, null, mensaje),
        );
        await alFallar?.call();
        return _Desenlace.fallida;
    }
  }

  Future<int> _descargar() async {
    final ubicacionJson = await _db.leerEstado(DatoSync.ubicacionRef);
    if (ubicacionJson == null) return 0;
    final u = Ubicacion.desdeJson(ubicacionJson);
    var total = 0;
    final ahora = _reloj();

    // Emergencia: solo el servidor la declara o la cierra.
    try {
      final e = await _api.emergenciaActivaEn(lat: u.lat, lng: u.lng);
      final emergencia = e == null ? null : Emergencia.desdeMapa(e);
      if (emergencia == null) {
        await _db.borrarEstado(DatoSync.emergencia);
      } else {
        await _db.guardarEstado(DatoSync.emergencia, emergencia.aJson(), ahora);
      }
      await _db.guardarEstado(
        DatoSync.emergenciaConsultadaEn,
        ahora.toUtc().toIso8601String(),
        ahora,
      );
      _emitir(
        _modo.copiar(
          emergencia: () => emergencia,
          emergenciaConfirmadaEn: () => ahora,
        ),
      );
    } catch (_) {
      // Se conserva la última conocida.
    }

    // Recursos (hospitales, refugios, teléfonos): son la copia que se usa
    // SIN red durante un desastre. Se reemplaza solo con una respuesta
    // completa y válida; una lista vacía no borra lo que ya había.
    try {
      final recursos = await _api.recursosCercanos(lat: u.lat, lng: u.lng);
      // Se valida todo ANTES de tocar la tabla (una fila rota no la deja a
      // medias ni vacía).
      final nuevos = [
        for (final r in recursos) _recursoDesdeServidor(r, ahora),
      ];
      await _db.transaction(() async {
        if (nuevos.isEmpty) {
          // Una lista vacía puede ser un fallo del servidor, una zona mal
          // calculada o RLS. Sin datos con los que reemplazarla, se
          // conserva la última copia buena.
          return;
        }
        await _db.delete(_db.recursosEmergencia).go();
        for (final c in nuevos) {
          await _db.into(_db.recursosEmergencia).insert(c);
        }
      });
      total += nuevos.length;
    } catch (_) {
      // Red caída / sesión caducada / respuesta inválida: copia intacta.
    }

    try {
      final filas = await _api.publicacionesCercanas(
        lat: u.lat,
        lng: u.lng,
        radioM: radioDescargaM,
      );
      final nuevas = [for (final f in filas) companionDesdeServidor(f, ahora)];
      final recibidos = [for (final c in nuevas) c.clientId.value];
      final depurar = _puedeDepurarZona(filas.length);
      await _db.transaction(() async {
        // Primero se guarda lo recibido (nunca se pierde por la depuración).
        for (final c in nuevas) {
          await _db
              .into(_db.publicaciones)
              .insert(
                c,
                onConflict: DoUpdate(
                  (_) => c,
                  target: [_db.publicaciones.clientId],
                ),
              );
        }
        if (!depurar) return;
        // Caché de la zona: se quitan las AJENAS que ya no llegan, nunca lo
        // propio (pendiente o ya enviado: historial de mis publicaciones y
        // SOS, cuyo estado se refresca por id). Si la respuesta vino vacía
        // se conserva la copia previa durante [retencionZonaVacia]: un `[]`
        // puntual no vacía el tablón.
        final limite = ahora.subtract(retencionZonaVacia);
        await (_db.delete(_db.publicaciones)..where(
              (p) =>
                  p.pendiente.equals(false) &
                  p.esMia.equals(false) &
                  p.clientId.isNotIn(recibidos) &
                  (nuevas.isEmpty
                      ? p.sincronizadoEn.isSmallerThanValue(limite)
                      : const Constant(true)),
            ))
            .go();
      });
      total += filas.length;
    } catch (_) {
      // Red caída / JWT caducado / fila inválida: la caché queda intacta.
    }
    return total;
  }

  /// Cuánto se conserva la copia previa del tablón si el servidor responde
  /// `[]` (con sesión válida) antes de darla por vacía de verdad.
  static const retencionZonaVacia = Duration(hours: 24);

  /// Solo una respuesta FIABLE autoriza borrar publicaciones ajenas:
  /// - con sesión: sin ella (caducada, cerrada) RLS puede devolver `[]` con
  ///   HTTP 200 y parecería que la zona se vació;
  /// - completa: si llegó al tope `p_limite`, lo que falta puede seguir
  ///   activo más allá del corte.
  bool _puedeDepurarZona(int recibidas) =>
      _api.usuarioActual != null && recibidas < limitePublicacionesCercanas;

  static RecursosEmergenciaCompanion _recursoDesdeServidor(
    Map<String, dynamic> r,
    DateTime ahora,
  ) => RecursosEmergenciaCompanion.insert(
    id: r['id'] as String,
    nombre: r['nombre'] as String,
    tipo: r['tipo'] as String,
    telefono: Value(r['telefono'] as String?),
    direccion: Value(r['direccion'] as String?),
    zona: Value(r['zona'] as String?),
    lat: Value((r['lat'] as num?)?.toDouble()),
    lng: Value((r['lng'] as num?)?.toDouble()),
    orden: Value((r['orden'] as num?)?.toInt() ?? 100),
    actualizadoEn: ahora,
  );

  /// Fila de `publicaciones_cercanas` → caché local. Lo que llega ya viene
  /// filtrado por el servidor (ubicación aproximada y sin contacto si el
  /// usuario no está autorizado); aquí no se "mejora" nada.
  static PublicacionesCompanion companionDesdeServidor(
    Map<String, dynamic> f,
    DateTime ahora,
  ) => PublicacionesCompanion.insert(
    id: f['id'] as String,
    clientId: f['client_id'] as String,
    autorId: f['autor_id'] as String,
    autorNombre: Value((f['autor_nombre'] as String?) ?? 'Vecino'),
    autorVerificado: Value((f['autor_verificado'] as bool?) ?? false),
    tipo: f['tipo'] as String,
    categoria: Value((f['categoria'] as String?) ?? 'otro'),
    titulo: f['titulo'] as String,
    descripcion: Value(f['descripcion'] as String?),
    precioRef: Value(f['precio_ref'] as String?),
    contacto: Value(f['contacto'] as String?),
    lat: (f['lat'] as num).toDouble(),
    lng: (f['lng'] as num).toDouble(),
    radioM: Value((f['radio_m'] as num?)?.toInt() ?? 1000),
    estado: Value((f['estado'] as String?) ?? 'activa'),
    urgencia: Value((f['urgencia'] as num?)?.toInt()),
    emergenciaId: Value(f['emergencia_id'] as String?),
    creadoEn: DateTime.parse(f['creado_en'] as String),
    avales: Value((f['avales'] as num?)?.toInt() ?? 0),
    avaladoPorMi: Value((f['avalado_por_mi'] as bool?) ?? false),
    esMia: Value((f['es_mia'] as bool?) ?? false),
    pendiente: const Value(false),
    sincronizadoEn: Value(ahora),
  );

  void _emitir(ModoOperacion m) {
    _modo = m;
    if (!_cambios.isClosed) _cambios.add(m);
  }
}

enum _Desenlace { ok, aplazada, fallida, sinRed }

class _CambioFallo {
  _CambioFallo(this.estado, this.intentos, this.proximo, this.error);
  final String estado;
  final int intentos;
  final DateTime? proximo;
  final String error;

  OutboxCompanion aOutbox() => OutboxCompanion(
    estado: Value(estado),
    intentos: Value(intentos),
    proximoIntentoEn: Value(proximo),
    ultimoError: Value(_corto(error)),
  );

  AccionesPendientesCompanion aAccion() => AccionesPendientesCompanion(
    estado: Value(estado),
    intentos: Value(intentos),
    proximoIntentoEn: Value(proximo),
    ultimoError: Value(_corto(error)),
  );

  static String _corto(String s) => s.length <= 300 ? s : s.substring(0, 300);
}
