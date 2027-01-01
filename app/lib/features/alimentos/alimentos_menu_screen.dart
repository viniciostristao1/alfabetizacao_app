import 'package:flutter/material.dart';

import '../../models/categoria.dart';
import '../menu_categoria/menu_categoria_screen.dart';
import '../selecao/selecao_alimentos_screen.dart';
import 'alimentos_temas_screen.dart';

/// Menu de Alimentos: só os dados; a tela é a [MenuCategoriaScreen].
class AlimentosMenuScreen extends StatelessWidget {
  const AlimentosMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MenuCategoriaScreen(
      categoria: Categoria.alimentos,
      fundoDoNivel: (nivel) => switch (nivel) {
        Nivel.facil => 'assets/alimentos/alimentos_facil_hd.jpg',
        Nivel.media => 'assets/alimentos/alimentos_medio_hd.jpg',
        Nivel.dificil => 'assets/alimentos/alimentos_dificil_hd.jpg',
      },
      temas: (_) => const AlimentosTemasScreen(),
      selecao: (_) => const SelecaoAlimentosScreen(),
      rotuloSelecionar: 'SELECIONAR ALIMENTOS',
      tituloEscolhidos: '🍎  Meus alimentos',
    );
  }
}
