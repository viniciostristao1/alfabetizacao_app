import 'dart:math';

import 'package:alfabetizacao/models/categoria.dart';
import 'package:alfabetizacao/services/grade_caca.dart';
import 'package:flutter_test/flutter_test.dart';

/// O dedo sai do meio da 1ª letra e para em cima da última (com a folga de um
/// dedo de criança). Toda palavra escondida tem de ser achada assim, em
/// qualquer nível, e também de trás para frente. Na v0.107.0, de 30% a 37% destes
/// arrastos falhavam (e quase todos os invertidos, no Fácil e na Média).
void main() {
  for (final nivel in Nivel.values) {
    for (final invertido in [false, true]) {
      test('${nivel.rotulo}: o dedo na última letra acha a palavra'
          '${invertido ? ' (de trás para frente)' : ''}', () {
        final falhas = <String>{};
        var total = 0;
        for (var seed = 0; seed < 40; seed++) {
          final g = gerarGrade(
            palavrasParaCaca(Categoria.animais, nivel),
            tamanho: tamanhoParaNivel(nivel),
            direcoes: direcoesParaNivel(nivel),
            nPalavras: nPalavrasParaNivel(nivel),
            rng: Random(seed),
          );
          for (final e in g.escondidas) {
            final cels = invertido ? e.celulas.reversed.toList() : e.celulas;
            final a = cels.first, b = cels.last;
            // Dedo torto: até 30% da célula para cada lado.
            for (final (fr, fc) in [
              (0.0, 0.0),
              (0.3, -0.3),
              (-0.3, 0.3),
              (-0.3, -0.3),
              (0.3, 0.3),
            ]) {
              total++;
              final t = normalizarArrasto(
                a,
                b.r - a.r + fr,
                b.c - a.c + fc,
                direcoesDoDedo(direcoesParaNivel(nivel)),
                tamanho: g.tamanho,
              );
              if (conferirSelecao(t, g.escondidas)?.texto != e.texto) {
                falhas.add(
                  '${e.texto} $a→$b dedo($fr,$fc) pegou ${t.length} letras',
                );
              }
            }
          }
        }
        expect(
          falhas,
          isEmpty,
          reason: '${falhas.length} de $total arrastos falharam',
        );
      });
    }
  }

  const gato = PalavraEscondida(
    texto: 'gato',
    grade: 'GATO',
    celulas: [
      Pos(0, 1), Pos(0, 2), Pos(0, 3), Pos(0, 4), //
    ],
  );

  test('uma letra a mais na ponta vale; a menos ou duas a mais, não', () {
    List<Pos> linha(int de, int ate) => [
      for (var c = de; c <= ate; c++) Pos(0, c),
    ];
    expect(conferirSelecao(linha(1, 4), [gato]), gato);
    expect(conferirSelecao(linha(1, 5), [gato]), gato);
    expect(conferirSelecao(linha(0, 4), [gato]), gato);
    expect(conferirSelecao(linha(1, 3), [gato]), isNull);
    expect(conferirSelecao(linha(0, 5), [gato]), isNull);
  });

  test('a faixa nunca sai da grade', () {
    final t = normalizarArrasto(const Pos(1, 1), 0, -9, {
      Direcao.oeste,
    }, tamanho: 6);
    expect(t, [const Pos(1, 1), const Pos(1, 0)]);
  });
}
