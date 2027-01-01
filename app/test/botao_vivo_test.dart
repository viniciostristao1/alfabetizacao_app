import 'package:alfabetizacao/features/alimentos/alimentos_menu_screen.dart';
import 'package:alfabetizacao/features/espaco/espaco_menu_screen.dart';
import 'package:alfabetizacao/features/futebol/futebol_menu_screen.dart';
import 'package:alfabetizacao/features/nomes/nomes_menu_screen.dart';
import 'package:alfabetizacao/features/objetos/objetos_menu_screen.dart';
import 'package:alfabetizacao/widgets/botao_vivo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const menus = <String, Widget>{
    'Objetos': ObjetosMenuScreen(),
    'Alimentos': AlimentosMenuScreen(),
    'Nomes': NomesMenuScreen(),
    'Espaço': EspacoMenuScreen(),
    'Futebol': FutebolMenuScreen(),
  };
  for (final m in menus.entries) {
    testWidgets('${m.key}: os 4 botões com o seu bicho', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(800, 360);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(home: m.value));
      await tester.pumpAndSettle(); // as animações têm fim
      for (final b in ['🐣', '🦊', '🦁', '🐵']) {
        expect(find.text(b), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('o bicho não rouba o toque e o botão afunda no dedo', (
    tester,
  ) async {
    var toques = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 200,
            height: 100,
            child: BotaoVivo(
              bicho: '🦁',
              child: Material(child: InkWell(onTap: () => toques++)),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final g = await tester.startGesture(tester.getCenter(find.text('🦁')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale,
      0.94,
    );
    await g.up();
    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, 1);
    expect(toques, 1);
  });

  testWidgets('com "remover animações", tudo nasce no lugar', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: BotaoVivo(ordem: 5, bicho: '🐣', child: Text('x')),
        ),
      ),
    );
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    expect(
      tester
          .widget<FadeTransition>(
            find.descendant(
              of: find.byType(BotaoVivo),
              matching: find.byType(FadeTransition),
            ),
          )
          .opacity
          .value,
      1,
    );
  });
}
