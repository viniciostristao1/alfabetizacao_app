import 'dart:io';

import 'package:alfabetizacao/features/caca_palavras/caca_menu_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T009: o fundo do menu existe no bundle e a tela abre com ele.
void main() {
  test('pubspec registra assets/caca/caca_fundo.png', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec.contains('assets/caca/caca_fundo.png'), isTrue);
  });

  testWidgets('menu abre com a imagem de fundo', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: CacaMenuScreen()),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final imagem = find.byWidgetPredicate((w) =>
        w is Image &&
        w.image is AssetImage &&
        (w.image as AssetImage).assetName ==
            'assets/caca/caca_fundo.png');
    expect(imagem, findsOneWidget);
    // Menu segue funcional sobre o fundo.
    expect(find.text('JOGAR'), findsOneWidget);
    expect(find.byKey(const Key('caca-resumo')), findsOneWidget);
  });
}
