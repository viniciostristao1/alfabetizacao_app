import 'dart:io';

import 'package:alfabetizacao/features/espaco/espaco_menu_screen.dart';
import 'package:alfabetizacao/features/estudo/estudo_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Espaço › Fácil/Médio/Difícil usam a cena HD (JPG 90) como fundo do Estudo.
const _hdFacil = 'assets/espaco/espaco_facil_hd.jpg';
const _hdMedio = 'assets/espaco/espaco_medio_hd.jpg';
const _hdDificil = 'assets/espaco/espaco_dificil_hd.jpg';

void main() {
  test('asset HD existe, está no pubspec e é leve', () {
    for (final a in [_hdFacil, _hdMedio, _hdDificil]) {
      expect(File('pubspec.yaml').readAsStringSync().contains(a), isTrue);
      final f = File(a);
      expect(f.existsSync(), isTrue);
      expect(f.lengthSync(), lessThan(1024 * 1024));
    }
  });

  for (final c in {'Fácil': _hdFacil, 'Médio': _hdMedio, 'Difícil': _hdDificil}
      .entries) {
    testWidgets('${c.key} abre o Estudo com o fundo HD', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: EspacoMenuScreen()));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text(c.key));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 1));
    final estudo = tester.widget<EstudoScreen>(find.byType(EstudoScreen));
    expect(estudo.fundoImagem, c.value);
    });
  }
}
