import 'dart:io';

import 'package:alfabetizacao/features/alimentos/alimentos_menu_screen.dart';
import 'package:alfabetizacao/features/estudo/estudo_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Alimentos › Fácil/Médio/Difícil usam a cena HD (JPG 90) como fundo do Estudo.
const _hdFacil = 'assets/alimentos/alimentos_facil_hd.jpg';
const _hdMedio = 'assets/alimentos/alimentos_medio_hd.jpg';
const _hdDificil = 'assets/alimentos/alimentos_dificil_hd.jpg';

Future<EstudoScreen> _abre(WidgetTester tester, String rotulo) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = const Size(800, 360);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(const MaterialApp(home: AlimentosMenuScreen()));
  await tester.pump(const Duration(milliseconds: 200));
  await tester.tap(find.text(rotulo));
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(seconds: 1));
  return tester.widget<EstudoScreen>(find.byType(EstudoScreen));
}

void main() {
  test('assets HD existem, estão no pubspec e são leves', () {
    for (final a in [_hdFacil, _hdMedio, _hdDificil]) {
      expect(File('pubspec.yaml').readAsStringSync().contains(a), isTrue);
      final f = File(a);
      expect(f.existsSync(), isTrue);
      expect(f.lengthSync(), lessThan(1024 * 1024));
    }
  });

  testWidgets('Fácil abre o Estudo com o fundo HD', (tester) async {
    expect((await _abre(tester, 'Fácil')).fundoImagem, _hdFacil);
  });

  testWidgets('Médio abre o Estudo com o fundo HD', (tester) async {
    expect((await _abre(tester, 'Médio')).fundoImagem, _hdMedio);
  });

  testWidgets('Difícil abre o Estudo com o fundo HD', (tester) async {
    expect((await _abre(tester, 'Difícil')).fundoImagem, _hdDificil);
  });
}
