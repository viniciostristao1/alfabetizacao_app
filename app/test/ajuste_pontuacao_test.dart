import 'package:alfabetizacao/features/alimentos/alimentos_menu_screen.dart';
import 'package:alfabetizacao/features/home/home_screen.dart';
import 'package:alfabetizacao/services/progresso_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// O ajuste manual de moedas/nível saiu das Configurações e abre ao tocar no
/// selo "🪙 N · Nv X" (Home e telas de categoria).
Future<void> _paisagem(WidgetTester tester, Widget tela) async {
  tester.view.physicalSize = const Size(800, 360);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(MaterialApp(home: tela));
  await tester.pumpAndSettle();
}

Future<void> _ajustaEConfere(WidgetTester tester) async {
  // selo começa em 🪙 0 · Nv 1; tocar abre o ajuste
  expect(find.text('🪙 0 · Nv 1'), findsOneWidget);
  expect(find.text('Ajustar pontuação'), findsNothing);
  await tester.tap(find.text('🪙 0 · Nv 1'));
  await tester.pumpAndSettle();
  expect(find.text('Ajustar pontuação'), findsOneWidget);

  // + nas moedas → 1 (grava na hora)
  await tester.tap(find.byIcon(Icons.add_rounded).first);
  await tester.pumpAndSettle();
  expect(await ProgressoRepository.moedas(), 1);

  // segurar o + muda 10 → 11
  await tester.longPress(find.byIcon(Icons.add_rounded).first);
  await tester.pumpAndSettle();
  expect(await ProgressoRepository.moedas(), 11);

  // + no nível → XP 25 → Nv 2
  await tester.tap(find.byIcon(Icons.add_rounded).last);
  await tester.pumpAndSettle();
  expect(await ProgressoRepository.xp(), 25);
  expect(find.text('Nv 2'), findsOneWidget);

  // fechar: o selo da tela já mostra o valor novo
  await tester.tap(find.text('Pronto'));
  await tester.pumpAndSettle();
  expect(find.text('Ajustar pontuação'), findsNothing);
  expect(find.text('🪙 11 · Nv 2'), findsOneWidget);
}

void main() {
  testWidgets('Home: tocar no selo abre o ajuste e atualiza o selo',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await _paisagem(tester, const HomeScreen());
    await _ajustaEConfere(tester);
  });

  testWidgets('Alimentos (categoria): tocar no selo abre o ajuste',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await _paisagem(tester, const AlimentosMenuScreen());
    await _ajustaEConfere(tester);
  });

  testWidgets('Zerar tudo: pede confirmação e volta a 0 · Nv 1',
      (tester) async {
    SharedPreferences.setMockInitialValues({'moedas_v1': 42, 'xp_total_v1': 60});
    await _paisagem(tester, const HomeScreen());
    expect(find.text('🪙 42 · Nv 3'), findsOneWidget);
    await tester.tap(find.text('🪙 42 · Nv 3'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Zerar tudo'));
    await tester.pumpAndSettle();
    expect(find.text('Zerar tudo?'), findsOneWidget);
    await tester.tap(find.text('Zerar'));
    await tester.pumpAndSettle();
    expect(await ProgressoRepository.moedas(), 0);
    expect(await ProgressoRepository.xp(), 0);
    await tester.tap(find.text('Pronto'));
    await tester.pumpAndSettle();
    expect(find.text('🪙 0 · Nv 1'), findsOneWidget);
  });
}
