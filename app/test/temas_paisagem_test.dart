import 'package:alfabetizacao/features/alimentos/alimentos_temas_screen.dart';
import 'package:alfabetizacao/features/espaco/espaco_temas_screen.dart';
import 'package:alfabetizacao/features/estudo/estudo_screen.dart';
import 'package:alfabetizacao/features/nomes/nomes_temas_screen.dart';
import 'package:alfabetizacao/features/objetos/temas_screen.dart';
import 'package:alfabetizacao/features/temas/temas_config.dart';
import 'package:alfabetizacao/services/progresso_espaco_temas_fases.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tela comum de Temas (Objetos, Nomes, Alimentos, Espaço): as posições
/// seguem as contas das 4 telas antigas e o progresso salvo continua nas
/// mesmas chaves. SEM `pumpAndSettle`: o anel do próximo tema pulsa para sempre.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const geo = TemasGeo(w: 800, h: 400, dW: 1000, dH: 400, dx: 100, dy: 0);

  group('posições (contas das telas antigas)', () {
    test('Espaço: zigue-zague, x = w/5 · (i+1), y = 0,62h / 0,40h', () {
      const l = TemasZigueZague(yPar: 0.62, yImpar: 0.40);
      expect(l.centro(0, 4, geo), const Offset(160, 248));
      expect(l.centro(1, 4, geo), const Offset(320, 160));
      expect(l.centro(2, 4, geo), const Offset(480, 248));
      expect(l.centro(3, 4, geo), const Offset(640, 160));
      expect(l.area(4, geo), const Size(72, 24));
    });

    test('Nomes (y = 0,58h) e Alimentos (y = 0,69h): fila reta', () {
      const nomes = TemasZigueZague(yPar: 0.58, yImpar: 0.58);
      const alim = TemasZigueZague(yPar: 0.69, yImpar: 0.69);
      for (var i = 0; i < 4; i++) {
        // Ponto flutuante: 400 * 0,58 não dá exatamente 232.
        expect((nomes.centro(i, 4, geo) - Offset(160.0 * (i + 1), 232)).distance, lessThan(1e-9));
        expect((alim.centro(i, 4, geo) - Offset(160.0 * (i + 1), 276)).distance, lessThan(1e-9));
      }
    });

    test('Objetos: uma faixa da foto por tema, anel no meio, toque na faixa inteira', () {
      const l = TemasFaixas();
      expect(l.centro(0, 5, geo), const Offset(0, 200));
      expect(l.centro(2, 5, geo), const Offset(400, 200));
      expect(l.centro(4, 5, geo), const Offset(800, 200));
      expect(l.area(5, geo), const Size(200, 400));
    });
  });

  final telas = <(String, Widget, String, List<String>, String)>[
    ('Espaço', const EspacoTemasScreen(), 'VOLTAR ESPAÇO', ['planetas', 'naves', 'astros', 'missao'], 'fases_espaco_concluidas_v1'),
    ('Nomes', const NomesTemasScreen(), 'VOLTAR NOMES', ['curtos', 'medios', 'longos', 'compostos'], 'fases_nomes_temas_concluidas_v1'),
    ('Alimentos', const AlimentosTemasScreen(), 'VOLTAR ALIMENTOS', ['hortifruti', 'padaria', 'laticinios', 'acougue'], 'fases_alimentos_concluidas_v1'),
    ('Objetos', const TemasScreen(), 'VOLTAR OBJETOS', ['casa', 'museu', 'escola', 'cafeteria', 'bombeiros'], 'fases_objetos_temas_concluidas_v1'),
  ];

  for (final (nome, tela, voltar, chaves, chaveProgresso) in telas) {
    testWidgets('$nome: um anel por tema e os 5 botões', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(800, 400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(MaterialApp(home: tela));
      await tester.pump();

      expect(tester.takeException(), isNull);
      for (final c in chaves) {
        expect(find.byKey(ValueKey('tema_$c')), findsOneWidget, reason: c);
      }
      expect(find.text(voltar), findsOneWidget);
      expect(find.text('REINICIAR AVENTURA'), findsOneWidget);
      expect(find.text('VOLTAR INÍCIO'), findsOneWidget);
      expect(find.text('COLEÇÃO'), findsOneWidget);
      expect(find.text('INICIAR JOGO'), findsOneWidget);
    });

    testWidgets('$nome: o rótulo do botão segue o progresso salvo', (tester) async {
      tester.view.physicalSize = const Size(800, 400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues({chaveProgresso: [chaves.first]});
      await tester.pumpWidget(MaterialApp(home: tela));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('CONTINUAR JOGO'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('voltar de um tema concluído toca a faísca (não a festa) e termina sozinha', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: EspacoTemasScreen()));
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('tema_planetas')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(EstudoScreen), findsOneWidget);

    await tester.runAsync(() => ProgressoEspacoTemasFases.marcarConcluido('planetas'));
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(EstudoScreen), findsNothing);
    expect(find.text('CONTINUAR JOGO'), findsOneWidget);
    expect(find.byKey(const ValueKey('efeito_faisca')), findsOneWidget);
    expect(find.byKey(const ValueKey('efeito_festa')), findsNothing);
    await tester.pump(const Duration(milliseconds: 900)); // faísca no meio do caminho
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(milliseconds: 2000)); // efeito terminou
    expect(find.byKey(const ValueKey('efeito_faisca')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('concluir o último tema toca a festa (não a faísca) e ela termina sozinha', (tester) async {
    SharedPreferences.setMockInitialValues({
      'fases_espaco_concluidas_v1': ['planetas', 'naves', 'astros'],
    });
    tester.view.physicalSize = const Size(800, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: EspacoTemasScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    await tester.tap(find.byKey(const ValueKey('tema_missao')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(EstudoScreen), findsOneWidget);

    await tester.runAsync(() => ProgressoEspacoTemasFases.marcarConcluido('missao'));
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('REINICIAR JOGO'), findsOneWidget);
    expect(find.byKey(const ValueKey('efeito_festa')), findsOneWidget);
    expect(find.byKey(const ValueKey('efeito_faisca')), findsNothing);
    await tester.pump(const Duration(milliseconds: 1200));
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(milliseconds: 1600)); // passou dos 2,4 s
    expect(find.byKey(const ValueKey('efeito_festa')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('voltar sem concluir nada não toca efeito', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: EspacoTemasScreen()));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('tema_planetas')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byKey(const ValueKey('efeito_faisca')), findsNothing);
    expect(find.byKey(const ValueKey('efeito_festa')), findsNothing);
    expect(find.text('INICIAR JOGO'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
