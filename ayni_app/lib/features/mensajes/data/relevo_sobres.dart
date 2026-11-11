import 'package:supabase_flutter/supabase_flutter.dart';

/// Un sobre tal como lo guarda el buzón de Supabase.
typedef SobreRemoto = ({String id, String sobre});

/// Buzón de sobres sellados en Supabase (migración
/// `20261110120000_sobres_sellados`). El servidor solo ve el id, la
/// etiqueta seudónima del destinatario, bytes opacos y la caducidad.
abstract interface class RelevoSobres {
  /// Sube sobres (hasta 50); devuelve cuántos eran nuevos.
  Future<int> dejar(
    List<({String id, String para, String sobre, DateTime expira})> sobres,
  );

  /// Sobres vigentes para [etiquetas] (1 a 4).
  Future<List<SobreRemoto>> recoger(List<String> etiquetas);

  /// Borra del buzón los ya recogidos.
  Future<void> borrar(List<String> ids, List<String> etiquetas);
}

class RelevoSobresSupabase implements RelevoSobres {
  RelevoSobresSupabase(
    this._cliente, {
    this.limite = const Duration(seconds: 15),
  });

  /// Se pide al usarlo: el cliente puede no existir aún al crear el motor.
  final SupabaseClient Function() _cliente;
  final Duration limite;

  SupabaseClient get _sb => _cliente();

  @override
  Future<int> dejar(
    List<({String id, String para, String sobre, DateTime expira})> sobres,
  ) async {
    if (sobres.isEmpty) return 0;
    final r = await _sb
        .rpc<dynamic>(
          'dejar_sobres',
          params: {
            'p_sobres': [
              for (final s in sobres)
                {
                  'id': s.id,
                  'para': s.para,
                  'sobre': s.sobre,
                  'expira_en': s.expira.toUtc().millisecondsSinceEpoch,
                },
            ],
          },
        )
        .timeout(limite);
    return (r as num?)?.toInt() ?? 0;
  }

  @override
  Future<List<SobreRemoto>> recoger(List<String> etiquetas) async {
    final r = await _sb
        .rpc<dynamic>('recoger_sobres', params: {'p_para': etiquetas})
        .timeout(limite);
    return [
      for (final f in (r as List? ?? const []).cast<Map<String, dynamic>>())
        if (f['id'] is String && f['sobre'] is String)
          (id: f['id'] as String, sobre: f['sobre'] as String),
    ];
  }

  @override
  Future<void> borrar(List<String> ids, List<String> etiquetas) async {
    if (ids.isEmpty) return;
    await _sb
        .rpc<dynamic>(
          'borrar_sobres',
          params: {'p_ids': ids, 'p_para': etiquetas},
        )
        .timeout(limite);
  }
}
