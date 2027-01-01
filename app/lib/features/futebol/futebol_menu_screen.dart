import 'package:flutter/material.dart';

import '../../models/categoria.dart';
import '../menu_categoria/menu_categoria_screen.dart';
import '../selecao/selecao_futebol_screen.dart';
import 'futebol_posicoes_screen.dart';

/// Menu de Futebol: só os dados; a tela é a [MenuCategoriaScreen].
/// O botão "Temas" abre o quiz das posições (lousa tática do vestiário).
class FutebolMenuScreen extends StatelessWidget {
  const FutebolMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MenuCategoriaScreen(
      categoria: Categoria.futebol,
      fundoDoNivel: (nivel) => switch (nivel) {
        Nivel.facil => 'assets/futebol/futebol_facil_hd.jpg',
        Nivel.media => 'assets/futebol/futebol_medio_hd.jpg',
        Nivel.dificil => 'assets/futebol/futebol_dificil_hd.jpg',
      },
      temas: (_) => const FutebolPosicoesScreen(),
      selecao: (_) => const SelecaoFutebolScreen(),
      rotuloSelecionar: 'SELECIONAR FUTEBOL',
      tituloEscolhidos: '⚽  Meu futebol',
    );
  }
}
