import 'dart:math';

import 'package:flutter/material.dart';

/// Deixa um botão "vivo", sem mudar o que ele faz (o toque continua no [child]):
/// - **entrada:** cresce com um pulinho, um depois do outro ([ordem]);
/// - **toque:** afunda na hora em que o dedo encosta e volta ao soltar;
/// - **bicho:** um animal (emoji) espia no canto, dá dois pulinhos ao chegar e
///   pula de novo a cada toque. É só enfeite: não recebe toque nem é lido.
///
/// As animações têm FIM (o `pumpAndSettle` dos testes termina e a tela parada
/// não gasta bateria). Com "remover animações" ligado no Android, tudo aparece
/// parado, no lugar.
class BotaoVivo extends StatefulWidget {
  const BotaoVivo({
    super.key,
    required this.child,
    this.ordem = 0,
    this.bicho,
    this.fracaoBicho = 0.34,
    this.raio = 14,
  });

  final Widget child;

  /// Posição na fila da entrada (0 = primeiro).
  final int ordem;

  /// Emoji do animal; null = sem bicho.
  final String? bicho;

  /// Altura do bicho em relação à do botão.
  final double fracaoBicho;

  /// Canto do botão (o bicho sai de trás da borda, sem vazar).
  final double raio;

  @override
  State<BotaoVivo> createState() => _BotaoVivoState();
}

class _BotaoVivoState extends State<BotaoVivo> with TickerProviderStateMixin {
  static const _ms = 420;
  static const _passo = 70;

  late final AnimationController _entrada;
  late final CurvedAnimation _cresce;
  late final AnimationController _bicho;
  bool _apertado = false;
  bool _comecou = false;

  @override
  void initState() {
    super.initState();
    // Teto de 8 na fila: numa grade grande, o último não demora a aparecer.
    final espera = min(widget.ordem, 8) * _passo;
    final total = espera + _ms;
    _entrada = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: total),
    );
    _cresce = CurvedAnimation(
      parent: _entrada,
      curve: Interval(espera / total, 1),
    );
    _bicho = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_comecou) return;
    _comecou = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _entrada.value = 1;
      _bicho.value = 1;
      return;
    }
    _entrada.forward().whenComplete(() {
      if (mounted && widget.bicho != null) _bicho.forward();
    });
  }

  @override
  void dispose() {
    _cresce.dispose();
    _entrada.dispose();
    _bicho.dispose();
    super.dispose();
  }

  void _encostou(PointerDownEvent _) {
    setState(() => _apertado = true);
    if (widget.bicho != null &&
        !MediaQuery.disableAnimationsOf(context) &&
        _bicho.isCompleted) {
      _bicho.forward(from: 0.3); // já está de pé: só os pulinhos
    }
  }

  void _soltou(PointerEvent _) {
    if (_apertado) setState(() => _apertado = false);
  }

  @override
  Widget build(BuildContext context) {
    final bicho = widget.bicho;
    return Listener(
      onPointerDown: _encostou,
      onPointerUp: _soltou,
      onPointerCancel: _soltou,
      child: AnimatedScale(
        scale: _apertado ? 0.94 : 1,
        duration: Duration(milliseconds: _apertado ? 60 : 220),
        curve: _apertado ? Curves.easeOut : Curves.easeOutBack,
        child: FadeTransition(
          opacity: _cresce.drive(CurveTween(curve: const Interval(0, 0.5))),
          child: ScaleTransition(
            scale: _cresce.drive(
              Tween(
                begin: 0.82,
                end: 1.0,
              ).chain(CurveTween(curve: Curves.easeOutBack)),
            ),
            child: bicho == null
                ? widget.child
                : Stack(
                    fit: StackFit.passthrough,
                    children: [
                      widget.child,
                      Positioned.fill(
                        child: IgnorePointer(
                          child: ExcludeSemantics(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(widget.raio),
                              child: _Bicho(
                                emoji: bicho,
                                fracao: widget.fracaoBicho,
                                vida: _bicho,
                              ),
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

class _Bicho extends StatelessWidget {
  const _Bicho({required this.emoji, required this.fracao, required this.vida});

  final String emoji;
  final double fracao;
  final Animation<double> vida;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final t = (min(
          c.maxHeight * fracao,
          c.maxWidth * 0.3,
        )).clamp(18.0, 84.0);
        return Align(
          alignment: Alignment.bottomRight,
          child: Padding(
            padding: EdgeInsets.only(right: t * 0.12, bottom: t * 0.06),
            child: AnimatedBuilder(
              animation: vida,
              builder: (_, filho) {
                // 0→0,3: sobe de trás da borda. Depois, dois pulinhos.
                final sobe = Curves.easeOutBack.transform(
                  (vida.value / 0.3).clamp(0, 1),
                );
                final p = ((vida.value - 0.3) / 0.7).clamp(0.0, 1.0);
                final pulo = sin(p * 2 * pi).abs() * (1 - p * 0.5);
                return Transform.translate(
                  offset: Offset(0, t * 1.3 * (1 - sobe) - t * 0.28 * pulo),
                  child: Transform.rotate(
                    angle: sin(p * 4 * pi) * 0.16 * (1 - p),
                    child: filho,
                  ),
                );
              },
              child: Text(
                emoji,
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontSize: t * 0.82,
                  height: 1.15,
                  shadows: const [
                    Shadow(
                      color: Color(0x99000000),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
