import 'package:flutter/material.dart';

import '../../models/categoria.dart';
import '../../models/palavra.dart';
import '../../services/banco_palavras.dart';
import '../../services/progresso_repository.dart';
import '../../widgets/ajuste_pontuacao.dart';
import '../../widgets/botao_vivo.dart';
import '../estudo/estudo_screen.dart';

/// O bicho de cada nível, igual em todas as categorias: a criança que ainda não
/// lê aprende que o pintinho é o fácil e o leão é o difícil.
const kBichoDoNivel = {
  Nivel.facil: '🐣',
  Nivel.media: '🦊',
  Nivel.dificil: '🦁',
};
const kBichoDosTemas = '🐵';

/// Menu comum às categorias de palavras (PAISAGEM): 3 cenas em cima
/// (Fácil/Médio/Difícil) + 1 larga embaixo (Temas), com "SELECIONAR" para montar
/// a própria lista. Usam: Objetos, Alimentos, Nomes, Espaço e Futebol; cada um só
/// passa os seus dados em `xxx_menu_screen.dart`. As cenas dos botões são
/// `assets/<categoria>/<categoria>_{facil,medio,dificil,temas}.png`.
class MenuCategoriaScreen extends StatefulWidget {
  const MenuCategoriaScreen({
    super.key,
    required this.categoria,
    required this.fundoDoNivel,
    required this.temas,
    required this.selecao,
    required this.rotuloSelecionar,
    required this.tituloEscolhidos,
  });

  final Categoria categoria;

  /// Cena que vira o fundo do Estudo em cada nível.
  final String Function(Nivel) fundoDoNivel;

  /// Tela aberta pelo botão Temas.
  final WidgetBuilder temas;

  /// Tela de escolher palavras (devolve a lista).
  final WidgetBuilder selecao;
  final String rotuloSelecionar;
  final String tituloEscolhidos;

  @override
  State<MenuCategoriaScreen> createState() => _MenuCategoriaScreenState();
}

class _MenuCategoriaScreenState extends State<MenuCategoriaScreen> {
  int _moedas = 0;
  int _xp = 0;

  String get _pasta => widget.categoria.name;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final moedas = await ProgressoRepository.moedas();
    final xp = await ProgressoRepository.xp();
    if (mounted) {
      setState(() {
        _moedas = moedas;
        _xp = xp;
      });
    }
  }

  Future<void> _abrirNivel(Nivel nivel) async {
    final cat = widget.categoria;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => EstudoScreen(
          titulo: '${cat.emoji}  ${cat.rotulo} · ${nivel.rotulo}',
          palavras: palavrasDe(cat, nivel),
          fundoImagem: widget.fundoDoNivel(nivel),
        ),
      ),
    );
    if (mounted) _carregar();
  }

  Future<void> _abrirTemas() async {
    await Navigator.of(context).push(MaterialPageRoute(builder: widget.temas));
    if (mounted) _carregar();
  }

  Future<void> _selecionar() async {
    final escolhidos = await Navigator.of(
      context,
    ).push<List<Palavra>>(MaterialPageRoute(builder: widget.selecao));
    if (escolhidos == null || escolhidos.isEmpty) return;
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => EstudoScreen(
          titulo: widget.tituloEscolhidos,
          palavras: escolhidos,
          manterPaisagemAoSair: true,
          fundoImagem: 'assets/$_pasta/${_pasta}_temas.png',
        ),
      ),
    );
    if (mounted) _carregar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                flex: 5,
                child: Row(
                  children: [
                    Expanded(
                      child: _CenaBotao(
                        asset: 'assets/$_pasta/${_pasta}_facil.png',
                        legenda: 'Fácil',
                        ordem: 0,
                        bicho: kBichoDoNivel[Nivel.facil]!,
                        cor: Nivel.facil.cor,
                        onTap: () => _abrirNivel(Nivel.facil),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: _CenaBotao(
                        asset: 'assets/$_pasta/${_pasta}_medio.png',
                        legenda: 'Médio',
                        ordem: 1,
                        bicho: kBichoDoNivel[Nivel.media]!,
                        cor: Nivel.media.cor,
                        onTap: () => _abrirNivel(Nivel.media),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: _CenaBotao(
                        asset: 'assets/$_pasta/${_pasta}_dificil.png',
                        legenda: 'Difícil',
                        ordem: 2,
                        bicho: kBichoDoNivel[Nivel.dificil]!,
                        cor: Nivel.dificil.cor,
                        onTap: () => _abrirNivel(Nivel.dificil),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Expanded(
                flex: 4,
                child: _CenaBotao(
                  asset: 'assets/$_pasta/${_pasta}_temas.png',
                  legenda: 'Temas',
                  ordem: 3,
                  bicho: kBichoDosTemas,
                  cor: widget.categoria.cor,
                  onTap: _abrirTemas,
                ),
              ),
            ],
          ),
          Positioned(
            top: 6,
            left: 6,
            child: SafeArea(
              child: Material(
                color: Colors.black.withValues(alpha: 0.45),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.of(context).pop(),
                  child: const Padding(
                    padding: EdgeInsets.all(12),
                    child: Icon(
                      Icons.arrow_back_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: ToqueAjustePontuacao(
                  onFechou: _carregar,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Text(
                      '🪙 $_moedas · Nv ${ProgressoRepository.nivelDe(_xp)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _BotaoTransparente(
                      icon: Icons.search,
                      texto: widget.rotuloSelecionar,
                      onTap: _selecionar,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BotaoTransparente extends StatelessWidget {
  const _BotaoTransparente({
    required this.icon,
    required this.texto,
    required this.onTap,
  });

  final IconData icon;
  final String texto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.55),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white24),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Text(
                texto,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CenaBotao extends StatelessWidget {
  const _CenaBotao({
    required this.asset,
    required this.legenda,
    required this.cor,
    required this.ordem,
    required this.bicho,
    required this.onTap,
  });

  final String asset;
  final String legenda;
  final Color cor;
  final int ordem;
  final String bicho;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BotaoVivo(
      ordem: ordem,
      bicho: bicho,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  asset,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.medium,
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.72),
                        ],
                      ),
                    ),
                    child: Text(
                      legenda,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            color: Colors.black.withValues(alpha: 0.6),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
