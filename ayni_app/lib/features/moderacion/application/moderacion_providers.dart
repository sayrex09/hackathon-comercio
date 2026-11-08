import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../community/application/comunidad_providers.dart';
import '../../community/data/api_comunidad.dart';

final emergenciasModeracionProvider =
    FutureProvider.autoDispose<List<EmergenciaResumen>>(
      (ref) => ref.watch(apiComunidadProvider).emergencias(),
    );

final resumenEmergenciaProvider = FutureProvider.autoDispose
    .family<ResumenEmergencia, String>(
      (ref, id) => ref.watch(apiComunidadProvider).resumenEmergencia(id),
    );
