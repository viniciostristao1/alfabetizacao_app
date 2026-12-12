import 'package:flutter/material.dart';

import '../../models/categoria.dart';
import '../../models/nomes_tema.dart';
import '../../models/palavra.dart';
import '../../services/banco_palavras.dart';
import '../../services/progresso_nomes_temas_fases.dart';
import '../colecao/colecao_nomes_screen.dart';
import '../estudo/estudo_screen.dart';
import '../temas/temas_config.dart';
import '../temas/temas_paisagem_screen.dart';

/// Temas de Nomes (PAISAGEM): foto da chegada com 4 círculos de fase em fila
/// (Curtos → Médios → Longos → Compostos). A tela é a comum de Temas
/// (`TemasPaisagemScreen`); aqui só ficam os dados de Nomes.
class NomesTemasScreen extends StatelessWidget {
  const NomesTemasScreen({super.key});

  @override
  Widget build(BuildContext context) => TemasPaisagemScreen(config: _config);
}

List<Palavra> _palavrasDoTema(String chave) {
  switch (NomesTema.porChave(chave)!) {
    case NomesTema.curtos:
      return palavrasDe(Categoria.nomes, Nivel.facil);
    case NomesTema.medios:
      return palavrasDe(Categoria.nomes, Nivel.media);
    case NomesTema.longos:
      return palavrasDe(Categoria.nomes, Nivel.dificil);
    case NomesTema.compostos:
      return palavrasDoTema('compostos');
  }
}

final TemasConfig _config = TemasConfig(
  nome: 'NOMES',
  foto: 'assets/nomes/nomes_temas_foto.png',
  fotoAspect: kNomesTemasFotoAspect,
  fases: [
    for (final t in NomesTema.values)
      TemaFase(chave: t.chave, rotulo: t.rotulo, emoji: t.emoji, cor: t.cor),
  ],
  layout: const TemasZigueZague(yPar: 0.58, yImpar: 0.58),
  carregar: ProgressoNomesTemasFases.carregar,
  reiniciar: ProgressoNomesTemasFases.reiniciar,
  estudo: (f) => EstudoScreen(
    titulo: '${f.emoji}  ${f.rotulo}',
    palavras: _palavrasDoTema(f.chave),
    manterPaisagemAoSair: true,
    nomesTemaConcluivel: f.chave,
    fundoImagem: 'assets/nomes/nomes_temas_foto.png',
  ),
  colecao: () => const ColecaoNomesScreen(),
  emojiColecao: '🔤',
  textoReiniciar: 'As fases de Nomes voltarão ao início. As palavras continuam todas lá.',
);
