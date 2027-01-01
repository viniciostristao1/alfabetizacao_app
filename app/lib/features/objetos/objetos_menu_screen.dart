import 'package:flutter/material.dart';

import '../../models/categoria.dart';
import '../menu_categoria/menu_categoria_screen.dart';
import '../selecao/selecao_objetos_screen.dart';
import 'temas_screen.dart';

/// Menu de Objetos: só os dados; a tela é a [MenuCategoriaScreen].
class ObjetosMenuScreen extends StatelessWidget {
  const ObjetosMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MenuCategoriaScreen(
      categoria: Categoria.objetos,
      fundoDoNivel: (nivel) => switch (nivel) {
        Nivel.facil => 'assets/objetos/objetos_facil_hd.jpg',
        Nivel.media => 'assets/objetos/objetos_medio_hd.jpg',
        Nivel.dificil => 'assets/objetos/objetos_dificil_hd.jpg',
      },
      temas: (_) => const TemasScreen(),
      selecao: (_) => const SelecaoObjetosScreen(),
      rotuloSelecionar: 'SELECIONAR OBJETOS',
      tituloEscolhidos: '🧸  Meus objetos',
    );
  }
}
