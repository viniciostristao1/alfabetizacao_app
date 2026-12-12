import 'package:flutter/material.dart';

import '../../models/tema.dart';
import '../../services/banco_palavras.dart';
import '../../services/progresso_objetos_temas_fases.dart';
import '../colecao/colecao_objetos_screen.dart';
import '../estudo/estudo_screen.dart';
import '../temas/temas_config.dart';
import '../temas/temas_paisagem_screen.dart';

/// Temas de Objetos (PAISAGEM): foto da cidade com uma faixa por tema (Casa →
/// Museu → Escola → Cafeteria → Bombeiros); o toque vale na faixa inteira. A
/// tela é a comum de Temas (`TemasPaisagemScreen`); aqui só ficam os dados de
/// Objetos.
class TemasScreen extends StatelessWidget {
  const TemasScreen({super.key});

  @override
  Widget build(BuildContext context) => TemasPaisagemScreen(config: _config);
}

final TemasConfig _config = TemasConfig(
  nome: 'OBJETOS',
  foto: 'assets/objetos/objetos_temas_foto.png',
  fotoAspect: kTemasFotoAspect,
  fases: [
    for (final t in Tema.values)
      TemaFase(chave: t.chave, rotulo: t.rotulo, emoji: t.emoji, cor: t.cor),
  ],
  layout: const TemasFaixas(),
  carregar: ProgressoObjetosTemasFases.carregar,
  reiniciar: ProgressoObjetosTemasFases.reiniciar,
  estudo: (f) => EstudoScreen(
    titulo: '${f.emoji}  ${f.rotulo}',
    palavras: palavrasDoTema(f.chave),
    manterPaisagemAoSair: true,
    objetosTemaConcluivel: f.chave,
    fundoImagem: 'assets/objetos/objetos_temas_foto.png',
  ),
  colecao: () => const ColecaoObjetosScreen(),
  emojiColecao: '🧸',
  textoReiniciar: 'As fases voltarão ao início. As palavras continuam todas lá.',
);
