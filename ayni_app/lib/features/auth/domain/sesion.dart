/// Identidad mínima de la sesión actual.
class Sesion {
  const Sesion({required this.usuarioId, required this.anonima});

  final String usuarioId;
  final bool anonima;

  @override
  bool operator ==(Object other) =>
      other is Sesion &&
      other.usuarioId == usuarioId &&
      other.anonima == anonima;

  @override
  int get hashCode => Object.hash(usuarioId, anonima);
}
