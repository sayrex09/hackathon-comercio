import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_prueba.dart';

/// Los textos que genera Material (flecha atrás, cerrar hojas, «pestaña 1
/// de 4», copiar/pegar) los lee TalkBack: deben estar en español.
void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  testApp('los textos del sistema salen en español', (tester, app) async {
    final contexto = tester.element(find.byType(Scaffold).first);
    final textos = MaterialLocalizations.of(contexto);
    expect(Localizations.localeOf(contexto).languageCode, 'es');
    expect(textos.backButtonTooltip, isNot('Back'));
    expect(textos.closeButtonTooltip, isNot('Close'));
    expect(textos.modalBarrierDismissLabel, isNot('Dismiss'));
    expect(textos.tabLabel(tabIndex: 1, tabCount: 4), contains('de 4'));
  });
}
