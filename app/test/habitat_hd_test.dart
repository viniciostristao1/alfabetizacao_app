import 'package:alfabetizacao/features/estudo/estudo_screen.dart';
import 'package:alfabetizacao/features/habitat/habitat_map_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Animais › Ártico, Savana, Selva, Aquático e Aves/Fazenda usam a cena HD (JPG 90) como
/// fundo do Estudo. Chave = texto EXATO da célula do mapa (emoji + rótulo em
/// maiúsculas, como o `_Nome`): `textContaining('SELVA')` pegava outro widget.
const _hd = {
  '❄️  ÁRTICO': 'assets/habitats/habitat_artico_hd.jpg',
  '🦁  SAVANA': 'assets/habitats/habitat_savana_hd.jpg',
  '🌴  SELVA': 'assets/habitats/habitat_selva_hd.jpg',
  '🐠  AQUÁTICO': 'assets/habitats/habitat_aquatico_hd.jpg',
  '🦅  AVES E FAZENDA': 'assets/habitats/habitat_aves_hd.jpg',
};

void main() {
  for (final c in _hd.entries) {
    testWidgets('${c.key} abre o Estudo com o fundo HD', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(800, 360);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const MaterialApp(home: HabitatMapScreen()));
      await tester.pump(const Duration(milliseconds: 300));
      // Toca DENTRO da célula, abaixo do rótulo: na Selva o selo de moedas
      // (canto sup. direito) cobre o rótulo em 800x360.
      final rotulo = tester.getCenter(find.text(c.key));
      await tester.tapAt(rotulo + const Offset(0, 60));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(seconds: 1));
      final estudo = tester.widget<EstudoScreen>(find.byType(EstudoScreen));
      expect(estudo.fundoImagem, c.value);
    });
  }
}
