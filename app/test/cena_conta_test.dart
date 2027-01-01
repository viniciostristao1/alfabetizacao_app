import 'package:alfabetizacao/features/contas/cena_conta.dart';
import 'package:alfabetizacao/features/contas/conta_estudo_screen.dart';
import 'package:alfabetizacao/models/conta.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Cada operação tem a sua cena (arte do dono, 2027-01-01); a divisão ainda não.
void main() {
  const soma = Conta(3, 4, true, 1);
  const sub = Conta(9, 4, false, 1);
  const mult = Conta(3, 4, false, 1, true);
  const div = Conta(12, 3, false, 1, false, true);

  test('soma no mar, subtração no deserto, multiplicação na floresta', () {
    expect(cenaDaConta(soma), 'assets/contas/contas_soma_hd.jpg');
    expect(cenaDaConta(sub), 'assets/contas/contas_subtracao_hd.jpg');
    expect(cenaDaConta(mult), 'assets/contas/contas_multiplicacao_hd.jpg');
    expect(cenaDaConta(div), isNull);
  });

  testWidgets('a cena troca com a conta, some na divisão e dá para desligar', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        home: ContaEstudoScreen(titulo: 'T', contas: [soma, sub, div]),
      ),
    );
    await tester.pumpAndSettle();
    Finder cena(Conta c) => find.byWidgetPredicate(
      (w) =>
          w is Image &&
          w.image is AssetImage &&
          (w.image as AssetImage).assetName == cenaDaConta(c),
    );
    final bolinha = find.byKey(const Key('conta-fundo-imagem'));
    expect(cena(soma), findsOneWidget);

    await tester.tap(find.text('Próximo'));
    await tester.pumpAndSettle();
    expect(cena(soma), findsNothing);
    expect(cena(sub), findsOneWidget);

    await tester.tap(find.text('Próximo'));
    await tester.pumpAndSettle();
    expect(find.byType(Image), findsNothing);
    expect(bolinha, findsNothing);

    // Volta para a soma e escolhe a bolinha branca: sem imagem.
    await tester.tap(find.text('Anterior'));
    await tester.pumpAndSettle();
    expect(bolinha, findsOneWidget);
    await tester.tapAt(tester.getCenter(bolinha) - const Offset(36, 0));
    await tester.pumpAndSettle();
    expect(find.byType(Image), findsNothing);
    await tester.tap(bolinha);
    await tester.pumpAndSettle();
    expect(cena(sub), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
