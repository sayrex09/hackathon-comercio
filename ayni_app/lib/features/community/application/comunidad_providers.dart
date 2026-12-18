import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/ayni_database.dart';
import '../../../core/db/db_providers.dart';
import '../../../core/errores/texto_error.dart';
import '../../../core/location/ubicacion_providers.dart';
import '../../../core/modos/modo_app.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../../core/sync/api_remota.dart';
import '../../../core/sync/sync_providers.dart';
import '../../auth/application/auth_providers.dart';
import '../data/api_comunidad.dart';
import '../data/comunidad_repository.dart';

final apiComunidadProvider = Provider<ApiComunidad>(
  (ref) => ApiComunidadSupabase(ref.watch(supabaseClientProvider)),
);

final comunidadRepositorioProvider = Provider<ComunidadRepositorio>(
  (ref) => ComunidadRepositorio(
    ref.watch(ayniDatabaseProvider),
    ref.watch(apiComunidadProvider),
  ),
);

final _todasProvider = StreamProvider<List<PublicacionLocal>>(
  (ref) => ref.watch(comunidadRepositorioProvider).vigilarTodas(),
);

/// Lista filtrada sobre la caché local (sirve sin red).
final publicacionesProvider =
    Provider.family<AsyncValue<List<PublicacionVista>>, FiltroPublicaciones>((
      ref,
      filtro,
    ) {
      final centro = ref.watch(ubicacionProvider.select((e) => e.ubicacion));
      final radio = ref.watch(radioProvider);
      return ref
          .watch(_todasProvider)
          .whenData(
            (filas) => filtrarYOrdenar(
              filas,
              centro: centro,
              radioM: radio,
              filtro: filtro,
            ),
          );
    });

final publicacionProvider = StreamProvider.family<PublicacionLocal?, String>(
  (ref, id) => ref.watch(comunidadRepositorioProvider).vigilarPublicacion(id),
);

final recursosProvider = StreamProvider<List<RecursoLocal>>(
  (ref) => ref.watch(comunidadRepositorioProvider).vigilarRecursos(),
);

final colaProvider = StreamProvider<List<OperacionCola>>(
  (ref) => ref.watch(comunidadRepositorioProvider).vigilarCola(),
);

final misSosProvider = StreamProvider<List<ReporteSosLocal>>((ref) {
  final uid = ref.watch(sesionProvider).value?.usuarioId;
  if (uid == null) return Stream.value(const []);
  return ref.watch(comunidadRepositorioProvider).vigilarMisSos(uid);
});

final estadosPropiosProvider = StreamProvider<Map<String, String>>(
  (ref) => ref.watch(comunidadRepositorioProvider).vigilarEstadosPropios(),
);

/// Respuestas (solo en línea). Se vuelve a pedir con `ref.invalidate`.
final respuestasProvider = FutureProvider.autoDispose
    .family<List<Respuesta>, String>(
      (ref, id) => ref.watch(comunidadRepositorioProvider).respuestas(id),
    );

/// Error de una acción, con un mensaje para el usuario.
class AccionError implements Exception {
  const AccionError(this.mensaje);
  final String mensaje;
  @override
  String toString() => mensaje;
}

const mensajeSinSesion =
    'Abre la app una vez con conexión para crear tu sesión; '
    'después podrás usarla sin red.';

final accionesProvider = Provider<AccionesComunidad>(AccionesComunidad.new);

/// Acciones del usuario. Todas las ESCRITURAS de comunidad pasan por la
/// cola local: se guardan primero en SQLite y el SyncEngine las envía (con
/// idempotencia) cuando hay conexión.
class AccionesComunidad {
  AccionesComunidad(this._ref);
  final Ref _ref;

  String _uid() {
    final uid = _ref.read(sesionProvider).value?.usuarioId;
    if (uid == null) throw const AccionError(mensajeSinSesion);
    return uid;
  }

  void _sincronizar() => unawaited(_ref.read(syncEngineProvider).sincronizar());

  Future<String> publicar({
    required String tipo,
    required String titulo,
    required String categoria,
    String? descripcion,
    String? precioRef,
    String? contacto,
    int? urgencia,
  }) async {
    final uid = _uid();
    // Publicar no es urgente: una lectura GPS reciente sirve (ahorra
    // batería). El SOS usa su propia regla, más estricta.
    final u = await _ref
        .read(ubicacionProvider.notifier)
        .paraEnviar(reutilizarSi: gpsReutilizableNormal);
    final modo = _ref.read(modoProvider).value;
    try {
      final id = await _ref
          .read(colaOfflineProvider)
          .crearPublicacion(
            autorId: uid,
            tipo: tipo,
            titulo: titulo,
            lat: u.lat,
            lng: u.lng,
            categoria: categoria,
            descripcion: descripcion,
            precioRef: _vacioANull(precioRef),
            contacto: _vacioANull(contacto),
            radioM: _ref.read(radioProvider),
            urgencia: urgencia,
            emergenciaId: tipo.startsWith('emergencia_')
                ? modo?.emergencia?.id
                : null,
          );
      _sincronizar();
      return id;
    } on ArgumentError catch (e) {
      throw AccionError('${e.message}');
    }
  }

  /// SOS: se guarda en el teléfono y se envía en cuanto haya conexión.
  /// Devuelve el id local; la UI muestra "guardado en este teléfono" hasta
  /// que el servidor lo confirme (nunca "entregado").
  Future<String> sos({
    required String categoria,
    String? titulo,
    String? descripcion,
    int urgencia = 3,
  }) async {
    final uid = _uid();
    // En un SOS no se espera al GPS si hay una lectura reciente (< 2 min).
    final actual = _ref.read(ubicacionProvider);
    final reciente =
        actual.esGps &&
        actual.tomadaEn != null &&
        DateTime.now().difference(actual.tomadaEn!) <
            const Duration(minutes: 2);
    final u = reciente
        ? actual.ubicacion
        : await _ref.read(ubicacionProvider.notifier).paraEnviar();
    final modo = _ref.read(modoProvider).value;
    final id = await _ref
        .read(colaOfflineProvider)
        .crearSos(
          autorId: uid,
          categoria: categoria,
          titulo: titulo,
          lat: u.lat,
          lng: u.lng,
          descripcion: _vacioANull(descripcion),
          urgencia: urgencia,
          emergenciaId: modo?.emergencia?.id,
        );
    _sincronizar();
    return id;
  }

  /// Retira un SOS que no ha salido del teléfono. Devuelve `false` si ya se
  /// estaba enviando.
  Future<bool> retirarSos(String id) => _ref
      .read(colaOfflineProvider)
      .retirarSosNoEnviado(autorId: _uid(), id: id);

  /// «Estoy a salvo»: cierra en el servidor un SOS que ya llegó.
  Future<void> marcarASalvo(String publicacionId) async {
    await _ref
        .read(colaOfflineProvider)
        .cambiarEstado(
          autorId: _uid(),
          publicacionId: publicacionId,
          estado: 'resuelta',
        );
    _sincronizar();
  }

  /// "Ofrezco ayuda" / "Voy en camino". Al llegar al servidor, éste nos
  /// autoriza a ver el contacto y la ubicación exacta (si aplica).
  Future<void> responder(
    PublicacionLocal p,
    String tipo, {
    String? texto,
  }) async {
    final uid = _uid();
    if (p.esMia && tipo != 'comentario') {
      throw const AccionError('Es tu publicación.');
    }
    // El servidor lo rechazaría (AY020): mejor no dejarlo en la cola.
    if (tipo != 'comentario' && !_ref.read(cuentaVerificadaProvider)) {
      throw const AccionError(
        'Verifica tu cuenta para avisar que vas a ayudar.',
      );
    }
    try {
      await _ref
          .read(colaOfflineProvider)
          .responder(
            autorId: uid,
            publicacionId: p.id,
            tipo: tipo,
            texto: _vacioANull(texto),
          );
    } on ArgumentError catch (e) {
      throw AccionError('${e.message}');
    }
    _sincronizar();
  }

  Future<void> avalar(PublicacionLocal p, {String? comentario}) async {
    final uid = _uid();
    if (p.esMia) throw const AccionError('No puedes avalar tu publicación.');
    final perfil = _ref.read(miPerfilProvider).value;
    if (perfil != null && !perfil.verificado) {
      throw const AccionError(
        'Verifica tu cuenta (Mi perfil) para avalar a un vecino.',
      );
    }
    final u = await _ref
        .read(ubicacionProvider.notifier)
        .paraEnviar(reutilizarSi: gpsReutilizableNormal);
    await _ref
        .read(colaOfflineProvider)
        .avalar(
          autorId: uid,
          publicacionId: p.id,
          lat: u.lat,
          lng: u.lng,
          comentario: _vacioANull(comentario),
        );
    _sincronizar();
  }

  Future<void> cambiarEstado(PublicacionLocal p, String estado) async {
    final uid = _uid();
    if (!p.esMia) throw const AccionError('Solo el autor cambia el estado.');
    await _ref
        .read(colaOfflineProvider)
        .cambiarEstado(autorId: uid, publicacionId: p.id, estado: estado);
    _sincronizar();
  }

  Future<void> reintentar(OperacionCola op) async {
    await _ref.read(comunidadRepositorioProvider).reintentar(op);
    await _ref.read(syncEngineProvider).sincronizar(forzar: true);
  }

  Future<void> reintentarTodas() async {
    await _ref.read(colaOfflineProvider).reintentarFallidas();
    await _ref.read(syncEngineProvider).sincronizar(forzar: true);
  }

  Future<void> descartar(OperacionCola op) =>
      _ref.read(comunidadRepositorioProvider).descartar(op);

  /// Lecturas en línea: si no hay servidor, el error es claro y la UI sigue
  /// mostrando la copia local.
  Future<bool> refrescar(String id) => _enLinea(
    () => _ref
        .read(comunidadRepositorioProvider)
        .refrescar(id, _ref.read(ubicacionProvider).ubicacion),
  );

  Future<int> refrescarPropias() => _enLinea(
    () => _ref
        .read(comunidadRepositorioProvider)
        .refrescarPropias(_ref.read(ubicacionProvider).ubicacion),
  );

  static Future<T> _enLinea<T>(Future<T> Function() op) async {
    try {
      return await op();
    } on ErrorRemoto catch (e) {
      throw AccionError(
        e.clase == ClaseError.red
            ? 'Sin conexión: se muestra la última copia guardada.'
            : textoDeError(e),
      );
    }
  }

  static String? _vacioANull(String? s) {
    final t = s?.trim();
    return (t == null || t.isEmpty) ? null : t;
  }
}
