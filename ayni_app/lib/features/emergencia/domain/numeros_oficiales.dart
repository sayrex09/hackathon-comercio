/// Números oficiales de emergencia del Perú (gratuitos, 24 h).
///
/// Verificados el 2026-11-07 en fuentes del Estado:
/// - PCM, https://www.gob.pe/547-telefonos-de-emergencia : Central policial
///   105, Defensa Civil 115, Bomberos 116, SAMU 106 (Lima y regiones con
///   servicio SAMU).
/// - PNP, https://www.gob.pe/institucion/pnp/contacto-y-numeros-de-emergencias :
///   105, 116, 115.
/// - Coinciden con `supabase/seed.sql` (recursos_emergencia).
///
/// Están en el código (no en la base) para que funcionen sin red y aunque
/// el directorio nunca se haya descargado.
class NumeroOficial {
  const NumeroOficial(this.numero, this.nombre, this.emoji, this.para);
  final String numero;
  final String nombre;
  final String emoji;

  /// Para qué llamar, en palabras simples.
  final String para;
}

const numerosOficiales = [
  NumeroOficial('105', 'Policía', '🚓', 'robo, violencia, peligro'),
  NumeroOficial('116', 'Bomberos', '🚒', 'incendio, rescate, fuga de gas'),
  NumeroOficial('106', 'SAMU', '🚑', 'ambulancia, urgencia médica'),
  NumeroOficial('115', 'Defensa Civil', '🏠', 'sismo, huaico, inundación'),
];

const avisoNoReemplaza =
    'Ayni no reemplaza a los servicios oficiales de emergencia. '
    'Si hay peligro para la vida, llama primero a uno de estos números. '
    'Tu pedido en Ayni solo avisa a vecinos.';
