import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app/tokens.dart';

/// Los 37 íconos de línea del Rediseño v4, exportados de Figma a
/// `assets/icons/`.
enum Icono {
  alert('alert'),
  arrowLeft('arrow-left'),
  book('book'),
  camera('camera'),
  checkCircle('check-circle'),
  chevronRight('chevron-right'),
  clock('clock'),
  droplet('droplet'),
  file('file'),
  flame('flame'),
  hammer('hammer'),
  heart('heart'),
  heartPulse('heart-pulse'),
  home('home'),
  info('info'),
  lock('lock'),
  map('map'),
  mapPin('map-pin'),
  message('message'),
  navigation('navigation'),
  paw('paw'),
  pencil('pencil'),
  phone('phone'),
  plusCircle('plus-circle'),
  qrCode('qr-code'),
  scissors('scissors'),
  search('search'),
  shield('shield'),
  siren('siren'),
  store('store'),
  thumbsUp('thumbs-up'),
  user('user'),
  users('users'),
  volume('volume'),
  wifiOff('wifi-off'),
  wrench('wrench'),
  zap('zap');

  const Icono(this.archivo);

  final String archivo;
  String get ruta => 'assets/icons/$archivo.svg';
}

/// Dibuja un [Icono]. Sin [color] toma el del `IconTheme` (así se adapta al
/// estado de la barra inferior). Sin [etiqueta] es decorativo para TalkBack.
class AyniIcono extends StatelessWidget {
  const AyniIcono(
    this.icono, {
    super.key,
    this.color,
    this.tamano = 24,
    this.etiqueta,
  });

  final Icono icono;
  final Color? color;
  final double tamano;
  final String? etiqueta;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    icono.ruta,
    width: tamano,
    height: tamano,
    colorFilter: ColorFilter.mode(
      color ?? IconTheme.of(context).color ?? AyniColor.texto,
      BlendMode.srcIn,
    ),
    semanticsLabel: etiqueta,
    excludeFromSemantics: etiqueta == null,
  );
}
