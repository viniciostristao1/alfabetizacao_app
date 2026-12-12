import 'package:flutter/material.dart';

import '../../models/alimentos_tema.dart';
import '../../services/banco_palavras.dart';
import '../../services/progresso_alimentos_fases.dart';
import '../colecao/colecao_alimentos_screen.dart';
import '../estudo/estudo_screen.dart';
import '../temas/temas_config.dart';
import '../temas/temas_paisagem_screen.dart';

/// Temas dos Alimentos (PAISAGEM): foto do supermercado com 4 círculos de fase
/// em fila (Hortifruti → Padaria → Laticínios → Açougue). A tela é a comum de
/// Temas (`TemasPaisagemScreen`); aqui só ficam os dados dos Alimentos. O enum
/// tem outros temas, que não entram neste caminho.
class AlimentosTemasScreen extends StatelessWidget {
  const AlimentosTemasScreen({super.key});

  @override
  Widget build(BuildContext context) => TemasPaisagemScreen(config: _config);
}

const _fasesDoCaminho = [
  AlimentosTema.hortifruti,
  AlimentosTema.padaria,
  AlimentosTema.laticinios,
  AlimentosTema.acougue,
];

final TemasConfig _config = TemasConfig(
  nome: 'ALIMENTOS',
  foto: 'assets/alimentos/alimentos_temas_foto.png',
  fotoAspect: kAlimentosTemasFotoAspect,
  fases: [
    for (final t in _fasesDoCaminho)
      TemaFase(chave: t.chave, rotulo: t.rotulo, emoji: t.emoji, cor: t.cor),
  ],
  layout: const TemasZigueZague(yPar: 0.69, yImpar: 0.69),
  carregar: ProgressoAlimentosFases.carregar,
  reiniciar: ProgressoAlimentosFases.reiniciar,
  estudo: (f) => EstudoScreen(
    titulo: '${f.emoji}  ${f.rotulo}',
    palavras: palavrasDoTema(f.chave),
    manterPaisagemAoSair: true,
    alimentosTemaConcluivel: f.chave,
    fundoImagem: 'assets/alimentos/alimentos_temas_foto.png',
  ),
  colecao: () => const ColecaoAlimentosScreen(),
  emojiColecao: '🍎',
  textoReiniciar: 'As fases dos Alimentos voltarão ao início. As palavras continuam todas lá.',
);
