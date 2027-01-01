import 'package:flutter/material.dart';

import '../../models/categoria.dart';
import '../menu_categoria/menu_categoria_screen.dart';
import '../selecao/selecao_espaco_screen.dart';
import 'espaco_temas_screen.dart';

/// Menu de Espaço: só os dados; a tela é a [MenuCategoriaScreen].
class EspacoMenuScreen extends StatelessWidget {
  const EspacoMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MenuCategoriaScreen(
      categoria: Categoria.espaco,
      fundoDoNivel: (nivel) => switch (nivel) {
        Nivel.facil => 'assets/espaco/espaco_facil_hd.jpg',
        Nivel.media => 'assets/espaco/espaco_medio_hd.jpg',
        Nivel.dificil => 'assets/espaco/espaco_dificil_hd.jpg',
      },
      temas: (_) => const EspacoTemasScreen(),
      selecao: (_) => const SelecaoEspacoScreen(),
      rotuloSelecionar: 'SELECIONAR ESPAÇO',
      tituloEscolhidos: '🚀  Meu espaço',
    );
  }
}
