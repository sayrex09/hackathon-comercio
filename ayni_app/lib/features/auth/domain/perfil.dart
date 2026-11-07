/// Perfil propio tal como lo devuelve la RPC `mi_perfil()`.
/// Las columnas sensibles de `perfiles` no se leen directamente
/// (ver docs/seguridad/2026-11-07-privacidad-y-permisos.md).
class Perfil {
  const Perfil({
    required this.id,
    required this.nombre,
    required this.rol,
    required this.verificado,
    this.avatarUrl,
    this.telefono,
  });

  factory Perfil.fromMap(Map<String, dynamic> m) => Perfil(
    id: m['id'] as String,
    nombre: (m['nombre'] as String?) ?? 'Vecino',
    avatarUrl: m['avatar_url'] as String?,
    telefono: m['telefono'] as String?,
    rol: (m['rol'] as String?) ?? 'vecino',
    verificado: (m['verificado'] as bool?) ?? false,
  );

  final String id;
  final String nombre;
  final String? avatarUrl;
  final String? telefono;
  final String rol;
  final bool verificado;

  bool get esModerador => rol == 'moderador';
}
