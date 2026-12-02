import 'package:alfabetizacao/features/estudo/estudo_screen.dart';
import 'package:alfabetizacao/features/futebol/futebol_menu_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Futebol › Fácil, Médio e Difícil usam a cena HD (JPG 90) como fundo do Estudo.
const _hdFacil = 'assets/futebol/futebol_facil_hd.jpg';
const _hdMedio = 'assets/futebol/futebol_medio_hd.jpg';
const _hdDificil = 'assets/futebol/futebol_dificil_hd.jpg';

void main() {
  for (final c in {
    'Fácil': _hdFacil,
    'Médio': _hdMedio,
    'Difícil': _hdDificil,
  }.entries) {
    testWidgets('${c.key} abre o Estudo com o fundo HD', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(800, 360);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const MaterialApp(home: FutebolMenuScreen()));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(find.text(c.key));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(seconds: 1));
      final estudo = tester.widget<EstudoScreen>(find.byType(EstudoScreen));
      expect(estudo.fundoImagem, c.value);
    });
  }
}
