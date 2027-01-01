import 'package:flutter/material.dart';

import '../../models/categoria.dart';
import '../menu_categoria/menu_categoria_screen.dart';
import '../selecao/selecao_nomes_screen.dart';
import 'nomes_temas_screen.dart';

/// Menu de Nomes: só os dados; a tela é a [MenuCategoriaScreen].
class NomesMenuScreen extends StatelessWidget {
  const NomesMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MenuCategoriaScreen(
      categoria: Categoria.nomes,
      fundoDoNivel: (nivel) => switch (nivel) {
        Nivel.facil => 'assets/nomes/nomes_facil.png',
        Nivel.media => 'assets/nomes/nomes_medio.png',
        Nivel.dificil => 'assets/nomes/nomes_dificil.png',
      },
      temas: (_) => const NomesTemasScreen(),
      selecao: (_) => const SelecaoNomesScreen(),
      rotuloSelecionar: 'SELECIONAR NOMES',
      tituloEscolhidos: '🔤  Meus nomes',
    );
  }
}
