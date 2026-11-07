import 'dart:math';

/// Utilidades geográficas y de formato, portadas de la PWA (src/lib/geo.ts)
/// para que ambas apps muestren lo mismo.

const _radioTierraM = 6371000.0;

/// Distancia en metros entre dos puntos (haversine), redondeada.
int distanciaM(double lat1, double lng1, double lat2, double lng2) {
  double rad(double g) => g * pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final h =
      pow(sin(dLat / 2), 2) +
      cos(rad(lat1)) * cos(rad(lat2)) * pow(sin(dLng / 2), 2);
  return (2 * _radioTierraM * asin(sqrt(h))).round();
}

/// "aquí mismo", "a 340 m", "a 1.2 km", "a 12 km".
String formatoDistancia(int? m) {
  if (m == null) return '';
  if (m < 50) return 'aquí mismo';
  if (m < 1000) return 'a ${(m / 10).round() * 10} m';
  return 'a ${(m / 1000).toStringAsFixed(m < 10000 ? 1 : 0)} km';
}

const _meses = [
  'ene',
  'feb',
  'mar',
  'abr',
  'may',
  'jun',
  'jul',
  'ago',
  'sept',
  'oct',
  'nov',
  'dic',
];

/// "ahora", "hace 5 min", "hace 3 h", "hace 2 d", "7 nov".
String haceCuanto(DateTime fecha, {DateTime? ahora}) {
  final n = ahora ?? DateTime.now();
  final min = (n.difference(fecha).inSeconds / 60).round();
  if (min < 1) return 'ahora';
  if (min < 60) return 'hace $min min';
  final h = (min / 60).round();
  if (h < 24) return 'hace $h h';
  final d = (h / 24).round();
  if (d < 30) return 'hace $d d';
  final l = fecha.toLocal();
  return '${l.day} ${_meses[l.month - 1]}';
}

/// Hora local "HH:mm".
String horaCorta(DateTime d) {
  final l = d.toLocal();
  return '${l.hour.toString().padLeft(2, '0')}:'
      '${l.minute.toString().padLeft(2, '0')}';
}

/// Enlace de WhatsApp a partir de un teléfono libre (si es peruano de 9
/// dígitos, agrega 51). `null` si no parece un número.
Uri? enlaceWhatsApp(String? telefono, String texto) {
  if (telefono == null) return null;
  var num = telefono.replaceAll(RegExp(r'\D'), '');
  if (num.length == 9) num = '51$num';
  if (num.length < 8) return null;
  return Uri.https('wa.me', '/$num', {'text': texto});
}

/// Enlace `tel:` (solo dígitos y +).
Uri? enlaceTelefono(String? telefono) {
  if (telefono == null) return null;
  final t = telefono.replaceAll(RegExp(r'[^\d+]'), '');
  return t.isEmpty ? null : Uri(scheme: 'tel', path: t);
}
