import 'package:flutter/material.dart';

import '../../models/espaco_tema.dart';
import '../../services/banco_palavras.dart';
import '../../services/progresso_espaco_temas_fases.dart';
import '../colecao/colecao_espaco_screen.dart';
import '../estudo/estudo_screen.dart';
import '../temas/temas_config.dart';
import '../temas/temas_paisagem_screen.dart';

/// Temas do Espaço (PAISAGEM): foto do hangar com 4 círculos de fase em
/// zigue-zague (Planetas → Naves → Astros → Missão). A tela é a comum de
/// Temas (`TemasPaisagemScreen`); aqui só ficam os dados do Espaço.
class EspacoTemasScreen extends StatelessWidget {
  const EspacoTemasScreen({super.key});

  @override
  Widget build(BuildContext context) => TemasPaisagemScreen(config: _config);
}

final TemasConfig _config = TemasConfig(
  nome: 'ESPAÇO',
  foto: 'assets/espaco/espaco_temas_foto.png',
  fotoAspect: kEspacoTemasFotoAspect,
  fases: [
    for (final t in EspacoTema.values)
      TemaFase(chave: t.chave, rotulo: t.rotulo, emoji: t.emoji, cor: t.cor),
  ],
  layout: const TemasZigueZague(yPar: 0.62, yImpar: 0.40),
  carregar: ProgressoEspacoTemasFases.carregar,
  reiniciar: ProgressoEspacoTemasFases.reiniciar,
  estudo: (f) => EstudoScreen(
    titulo: '${f.emoji}  ${f.rotulo}',
    palavras: palavrasDoTemaEspaco(f.chave),
    manterPaisagemAoSair: true,
    espacoTemaConcluivel: f.chave,
    fundoImagem: 'assets/espaco/espaco_temas_foto.png',
  ),
  colecao: () => const ColecaoEspacoScreen(),
  emojiColecao: '🚀',
  textoReiniciar: 'As fases do Espaço voltarão ao início. As palavras continuam todas lá.',
);
