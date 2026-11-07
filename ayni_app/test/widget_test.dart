import 'package:ayni_app/app/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('la app arranca con el tema normal (verde)', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: AyniApp()));
    expect(find.text('Ayni 2.0'), findsOneWidget);
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme!.colorScheme.primary, const Color(0xFF059669));
  });
}
