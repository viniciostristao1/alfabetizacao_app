import 'package:flutter/material.dart';

/// Uma fase (tema) no caminho da tela de Temas: o que a tela precisa saber
/// dela, igual para Objetos, Nomes, Alimentos e Espaço.
class TemaFase {
  const TemaFase({
    required this.chave,
    required this.rotulo,
    required this.emoji,
    required this.cor,
  });

  final String chave;
  final String rotulo;
  final String emoji;
  final Color cor;
}

/// Medidas da tela e da foto (já "cover"): `w`×`h` é a tela, `dW`×`dH` a foto
/// esticada por trás e `dx`/`dy` o quanto ela sobra para cada lado.
class TemasGeo {
  const TemasGeo({
    required this.w,
    required this.h,
    required this.dW,
    required this.dH,
    required this.dx,
    required this.dy,
  });

  final double w;
  final double h;
  final double dW;
  final double dH;
  final double dx;
  final double dy;
}

/// Onde ficam os anéis sobre a foto e qual a área de toque de cada um.
abstract class TemasLayout {
  const TemasLayout();

  /// Centro do anel `i` (de `n`), em pontos da tela.
  Offset centro(int i, int n, TemasGeo g);

  /// Área de toque de cada anel, centrada no anel.
  Size area(int n, TemasGeo g) => const Size(72, 24);
}

/// Anéis em fila, com x repartido pela largura da TELA e y alternando entre
/// `yPar` e `yImpar` (zigue-zague). Espaço, Nomes e Alimentos.
class TemasZigueZague extends TemasLayout {
  const TemasZigueZague({required this.yPar, required this.yImpar});

  final double yPar;
  final double yImpar;

  @override
  Offset centro(int i, int n, TemasGeo g) {
    final step = g.w / (n + 1);
    return Offset(step * (i + 1), g.h * (i.isEven ? yPar : yImpar));
  }
}

/// Uma faixa da FOTO por tema, de ponta a ponta na altura, com o anel no meio
/// dela. Objetos: o toque vale na faixa inteira.
class TemasFaixas extends TemasLayout {
  const TemasFaixas();

  @override
  Offset centro(int i, int n, TemasGeo g) => Offset((i + 0.5) * (g.dW / n) - g.dx, g.h / 2);

  @override
  Size area(int n, TemasGeo g) => Size(g.dW / n, g.h);
}

/// Tudo o que muda de uma categoria para outra na tela de Temas.
class TemasConfig {
  const TemasConfig({
    required this.nome,
    required this.foto,
    required this.fotoAspect,
    required this.fases,
    required this.layout,
    required this.carregar,
    required this.reiniciar,
    required this.estudo,
    required this.colecao,
    required this.emojiColecao,
    required this.textoReiniciar,
  });

  /// Em maiúsculas, para o botão `VOLTAR ESPAÇO`, `VOLTAR NOMES` etc.
  final String nome;
  final String foto;
  final double fotoAspect;
  final List<TemaFase> fases;
  final TemasLayout layout;
  final Future<List<String>> Function() carregar;
  final Future<void> Function() reiniciar;

  /// Tela de estudo do tema (já marcando a fase como concluível).
  final Widget Function(TemaFase fase) estudo;
  final Widget Function() colecao;
  final String emojiColecao;
  final String textoReiniciar;
}
