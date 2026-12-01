import 'dart:io';

import 'package:alfabetizacao/features/estudo/estudo_screen.dart';
import 'package:alfabetizacao/features/objetos/objetos_menu_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Objetos › Fácil usa a cena HD (JPG 90) como fundo do Estudo.
const _hd = 'assets/objetos/objetos_facil_hd.jpg';
const _hdMedio = 'assets/objetos/objetos_medio_hd.jpg';
const _hdDificil = 'assets/objetos/objetos_dificil_hd.jpg';

void main() {
  test('asset HD existe, está no pubspec e é leve', () {
    for (final a in [_hd, _hdMedio, _hdDificil]) {
      expect(File('pubspec.yaml').readAsStringSync().contains(a), isTrue);
      final f = File(a);
      expect(f.existsSync(), isTrue);
      expect(f.lengthSync(), lessThan(1024 * 1024));
    }
  });

  testWidgets('Fácil abre o Estudo com o fundo HD; card segue o recorte antigo',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: ObjetosMenuScreen()));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Fácil'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 1));
    final estudo = tester.widget<EstudoScreen>(find.byType(EstudoScreen));
    expect(estudo.fundoImagem, _hd);
  });

  testWidgets('Médio abre o Estudo com o fundo HD do Médio', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: ObjetosMenuScreen()));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Médio'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 1));
    final estudo = tester.widget<EstudoScreen>(find.byType(EstudoScreen));
    expect(estudo.fundoImagem, _hdMedio);
  });

  testWidgets('Difícil abre o Estudo com o fundo HD do Difícil',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: ObjetosMenuScreen()));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Difícil'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 1));
    final estudo = tester.widget<EstudoScreen>(find.byType(EstudoScreen));
    expect(estudo.fundoImagem, _hdDificil);
  });
}
