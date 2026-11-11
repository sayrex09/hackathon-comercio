import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/ayni_database.dart';
import '../../../core/db/db_providers.dart';
import '../../../core/nearby/nearby_providers.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../../core/sync/sync_providers.dart';
import '../../auth/application/auth_providers.dart';
import '../data/almacen_mensajes.dart';
import '../data/camara_qr.dart';
import '../data/canal_mensajes.dart';
import '../data/relevo_sobres.dart';
import '../domain/cripto_mensajes.dart';
import 'motor_mensajes.dart';

/// Buzón de sobres en Supabase. En pruebas, uno en memoria.
final relevoSobresProvider = Provider<RelevoSobres>(
  (ref) => RelevoSobresSupabase(() => ref.read(supabaseClientProvider)),
);

/// Batería y lectura de QR (Android). En pruebas, uno falso.
final nativoMensajesProvider = Provider<NativoMensajes>(
  (_) => const NativoMensajesAndroid(),
);

/// Una cámara nueva por pantalla de escaneo.
final camaraQrProvider = Provider<CamaraQr Function()>((_) => CamaraQrReal.new);

/// Entre una foto y la siguiente al buscar el código QR.
final pausaQrProvider = Provider<Duration>(
  (_) => const Duration(milliseconds: 600),
);

final almacenMensajesProvider = Provider<AlmacenMensajes>(
  (ref) => AlmacenMensajes(ref.watch(ayniDatabaseProvider)),
);

/// El motor vive mientras la app esté abierta (lo mantiene `AyniApp`):
/// escucha la red cercana y sube o recoge sobres en cada sincronización.
final motorMensajesProvider = Provider<MotorMensajes>((ref) {
  final servicio = ref.watch(nearbyServiceProvider);
  final almacenNearby = ref.watch(almacenNearbyProvider);
  final sync = ref.watch(syncEngineProvider);
  final motor = MotorMensajes(
    almacen: ref.watch(almacenMensajesProvider),
    servicio: servicio,
    relevo: ref.watch(relevoSobresProvider),
    nativo: ref.watch(nativoMensajesProvider),
    miDispositivo: () => almacenNearby.idDispositivo(DateTime.now().toUtc()),
  );
  servicio.conectarExtension(motor);
  // Corre después de los SOS (la cola va primero en cada sincronización).
  sync.registrarTareaEnLinea(() => motor.sincronizarEnLinea());
  motor.alHaberQueSubir = () {
    if (sync.modo.enLinea) unawaited(sync.sincronizar());
  };
  ref.listen(miPerfilProvider, (_, p) {
    final n = p.value?.nombre;
    if (n != null) unawaited(motor.recordarNombre(n));
  }, fireImmediately: true);
  ref.onDispose(motor.cerrar);
  return motor;
});

final miLlaveProvider = FutureProvider<LlavePublica>(
  (ref) async => (await ref.watch(motorMensajesProvider).identidad()).publica,
);

final miNombreMensajesProvider = StreamProvider<String>(
  (ref) => ref
      .watch(ayniDatabaseProvider)
      .select(ref.watch(ayniDatabaseProvider).syncEstado)
      .watch()
      .map(
        (filas) =>
            filas
                .where((f) => f.nombre == DatoSync.mensajesNombre.name)
                .firstOrNull
                ?.valor ??
            'Vecino',
      ),
);

final bandejaProvider = StreamProvider<List<ResumenConversacion>>(
  (ref) => ref.watch(almacenMensajesProvider).vigilarBandeja(),
);

final conversacionProvider =
    StreamProvider.family<List<MensajeChatFila>, String>(
      (ref, huella) =>
          ref.watch(almacenMensajesProvider).vigilarConversacion(huella),
    );

final contactoProvider = StreamProvider.family<ContactoConfianzaFila?, String>(
  (ref, huella) => ref.watch(almacenMensajesProvider).vigilarContacto(huella),
);

final barrioProvider = StreamProvider<List<MensajeChatFila>>(
  (ref) => ref.watch(almacenMensajesProvider).vigilarBarrio(),
);

final noLeidosBarrioProvider = StreamProvider<int>(
  (ref) => ref.watch(almacenMensajesProvider).vigilarNoLeidosBarrio(),
);

final mensajeProvider = StreamProvider.family<MensajeChatFila?, String>(
  (ref, id) => ref.watch(almacenMensajesProvider).vigilarMensaje(id),
);

/// Cuántos celulares llevan (portador) o recibieron (vecino) un mensaje.
final entregasProvider = StreamProvider.family<int, ({String id, String rol})>(
  (ref, k) => ref.watch(almacenMensajesProvider).vigilarEntregas(k.id, k.rol),
);

final candidatosProvider = StreamProvider<List<CandidatoContacto>>(
  (ref) => ref.watch(motorMensajesProvider).candidatos,
);

final llevarProvider = StreamProvider<bool>(
  (ref) => ref.watch(motorMensajesProvider).vigilarLlevar(),
);

final compartirInternetProvider = StreamProvider<bool>(
  (ref) => ref.watch(motorMensajesProvider).vigilarCompartirInternet(),
);

final cuidarBateriaProvider = StreamProvider<bool>(
  (ref) => ref.watch(motorMensajesProvider).vigilarCuidarBateria(),
);

final cargaAjenaProvider = StreamProvider<({int sobres, int vecinos})>(
  (ref) => ref.watch(almacenMensajesProvider).vigilarCarga(),
);

/// Último «Volvió el internet», hasta que la persona toca «Ver mensajes».
final resumenVueltaProvider = StreamProvider<ResumenVuelta?>(
  (ref) =>
      (ref
              .watch(ayniDatabaseProvider)
              .select(ref.watch(ayniDatabaseProvider).syncEstado)
            ..where((t) => t.nombre.equals(DatoSync.mensajesResumen.name)))
          .watchSingleOrNull()
          .map((f) => ResumenVuelta.deJson(f?.valor)),
);

final sobreProvider = StreamProvider.family<SobreTransitoFila?, String>(
  (ref, id) => ref.watch(almacenMensajesProvider).vigilarSobre(id),
);

/// Etiquetas de los contactos que están conectados por la red cercana.
final cercaProvider = StreamProvider<Set<String>>(
  (ref) => ref.watch(motorMensajesProvider).cerca,
);
