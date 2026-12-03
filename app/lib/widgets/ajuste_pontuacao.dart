import 'package:flutter/material.dart';

import '../services/progresso_repository.dart';
import '../theme/app_colors.dart';

/// Abre o ajuste manual das moedas 🪙 e do nível ⭐ do Davi (o pai/mãe corrige
/// a contagem, ou começa do zero). Cada toque já grava — não há "salvar".
/// Antes isso morava nas Configurações; agora vive no selo de moedas.
Future<void> abrirAjustePontuacao(BuildContext context) => showDialog<void>(
      context: context,
      builder: (_) => const _AjustePontuacaoDialog(),
    );

/// Envolve o selo "🪙 N · Nv X" de uma tela: tocar nele abre o ajuste e, ao
/// fechar, chama [onFechou] para a tela recarregar moedas e nível.
class ToqueAjustePontuacao extends StatelessWidget {
  const ToqueAjustePontuacao({
    super.key,
    required this.child,
    required this.onFechou,
  });

  final Widget child;
  final VoidCallback onFechou;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Ajustar moedas e nível',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () async {
          await abrirAjustePontuacao(context);
          onFechou();
        },
        child: child,
      ),
    );
  }
}

class _AjustePontuacaoDialog extends StatefulWidget {
  const _AjustePontuacaoDialog();

  @override
  State<_AjustePontuacaoDialog> createState() => _AjustePontuacaoDialogState();
}

class _AjustePontuacaoDialogState extends State<_AjustePontuacaoDialog> {
  int _moedas = 0;
  int _xp = 0;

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

  void _mudarMoedas(int delta) {
    final novo = (_moedas + delta).clamp(0, 999999);
    setState(() => _moedas = novo);
    ProgressoRepository.salvarMoedas(novo);
  }

  void _mudarNivel(int delta) {
    // O nível é derivado do XP; editar o nível ajusta o XP correspondente.
    final nivelAtual = ProgressoRepository.nivelDe(_xp);
    final novoNivel = (nivelAtual + delta).clamp(1, 99);
    if (novoNivel == nivelAtual) return;
    final novoXp = (novoNivel - 1) * ProgressoRepository.xpPorNivel;
    setState(() => _xp = novoXp);
    ProgressoRepository.salvarXp(novoXp);
  }

  /// Zera as moedas e o nível (XP) — "começar do zero". Pede confirmação.
  Future<void> _zerar() async {
    final zerar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Zerar tudo?'),
        content: const Text(
          'As moedas e o nível do Davi voltam a zero.',
          style: TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Zerar'),
          ),
        ],
      ),
    );
    if (zerar != true || !mounted) return;
    setState(() {
      _moedas = 0;
      _xp = 0;
    });
    await ProgressoRepository.salvarMoedas(0);
    await ProgressoRepository.salvarXp(0);
  }

  @override
  Widget build(BuildContext context) {
    final nivel = ProgressoRepository.nivelDe(_xp);
    return AlertDialog(
      backgroundColor: AppColors.surface,
      title: const Text('Ajustar pontuação'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'O toque muda 1; segurar pressionado muda 10 nas moedas.',
              style: TextStyle(fontSize: 14, color: AppColors.dim),
            ),
            const SizedBox(height: 12),
            _Linha(
              emoji: '🪙',
              rotulo: 'Moedas',
              valor: '$_moedas',
              onMenos: () => _mudarMoedas(-1),
              onMenosLongo: () => _mudarMoedas(-10),
              onMais: () => _mudarMoedas(1),
              onMaisLongo: () => _mudarMoedas(10),
            ),
            const SizedBox(height: 8),
            _Linha(
              emoji: '⭐',
              rotulo: 'Nível',
              valor: 'Nv $nivel',
              onMenos: () => _mudarNivel(-1),
              onMais: () => _mudarNivel(1),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _zerar,
          style: TextButton.styleFrom(foregroundColor: AppColors.danger),
          child: const Text('Zerar tudo'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Pronto'),
        ),
      ],
    );
  }
}

class _Linha extends StatelessWidget {
  const _Linha({
    required this.emoji,
    required this.rotulo,
    required this.valor,
    required this.onMenos,
    required this.onMais,
    this.onMenosLongo,
    this.onMaisLongo,
  });

  final String emoji;
  final String rotulo;
  final String valor;
  final VoidCallback onMenos;
  final VoidCallback onMais;
  final VoidCallback? onMenosLongo;
  final VoidCallback? onMaisLongo;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 24)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            rotulo,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
        ),
        BotaoMaisMenos(
            icon: Icons.remove_rounded,
            onTap: onMenos,
            onLongPress: onMenosLongo),
        SizedBox(
          width: 64,
          child: Center(
            child: Text(
              valor,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
          ),
        ),
        BotaoMaisMenos(
            icon: Icons.add_rounded, onTap: onMais, onLongPress: onMaisLongo),
      ],
    );
  }
}

/// Botão circular "−"/"+" dos ajustes de pontuação.
class BotaoMaisMenos extends StatelessWidget {
  const BotaoMaisMenos({
    super.key,
    required this.icon,
    required this.onTap,
    this.onLongPress,
  });

  final IconData icon;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      customBorder: const CircleBorder(),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: AppColors.surface2,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.lineStrong),
        ),
        child: Icon(icon, color: AppColors.text, size: 22),
      ),
    );
  }
}
