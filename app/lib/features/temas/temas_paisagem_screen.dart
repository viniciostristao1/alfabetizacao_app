import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../services/progresso_repository.dart';
import '../../theme/app_colors.dart';
import '../../widgets/ajuste_pontuacao.dart';
import 'temas_config.dart';

/// Efeito de comemoração ao voltar de um tema.
enum _Efeito { nenhum, faisca, festa }

/// Duração do efeito, em segundos (a faísca e a festa usam a mesma linha do tempo).
const double _kDuracaoEfeito = 2.4;

/// Instante, em segundos, em que a faísca chega ao próximo anel.
const double _kChegadaFaisca = 1.35;

/// Tela de Temas (PAISAGEM) de uma categoria: foto com um anel por tema,
/// caminho entre eles e os botões embaixo (voltar, reiniciar, início,
/// coleção, iniciar). Objetos, Nomes, Alimentos e Espaço usam esta tela; o que
/// muda de uma para outra vem do [TemasConfig].
///
/// Ao voltar de um tema recém-concluído, toca uma faísca no caminho até o
/// próximo anel; ao concluir o último, toca uma festa.
class TemasPaisagemScreen extends StatefulWidget {
  const TemasPaisagemScreen({super.key, required this.config});

  final TemasConfig config;

  @override
  State<TemasPaisagemScreen> createState() => _TemasPaisagemScreenState();
}

class _TemasPaisagemScreenState extends State<TemasPaisagemScreen> with SingleTickerProviderStateMixin {
  List<String> _concluidas = const [];
  int _moedas = 0;
  int _xp = 0;

  // Controle do efeito: criado aqui, no initState (um `late final` preguiçoso
  // nasceria só no dispose e quebraria o teste).
  late final AnimationController _efeito;
  _Efeito _modo = _Efeito.nenhum;
  int _idxEfeito = 0;

  TemasConfig get _cfg => widget.config;

  @override
  void initState() {
    super.initState();
    _efeito = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: (_kDuracaoEfeito * 1000).round()),
    )..addStatusListener((s) {
        if (s == AnimationStatus.completed && mounted) setState(() => _modo = _Efeito.nenhum);
      });
    _carregar();
    _carregarPontuacao();
  }

  @override
  void dispose() {
    _efeito.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    final c = await _cfg.carregar();
    if (mounted) setState(() => _concluidas = c);
  }

  Future<void> _carregarPontuacao() async {
    final moedas = await ProgressoRepository.moedas();
    final xp = await ProgressoRepository.xp();
    if (mounted) setState(() { _moedas = moedas; _xp = xp; });
  }

  String? get _proximaChave {
    for (final t in _cfg.fases) {
      if (!_concluidas.contains(t.chave)) return t.chave;
    }
    return null;
  }

  String get _rotuloIniciar {
    if (_concluidas.isEmpty) return 'INICIAR JOGO';
    if (_proximaChave != null) return 'CONTINUAR JOGO';
    return 'REINICIAR JOGO';
  }

  Future<void> _abrirTema(BuildContext context, TemaFase fase) async {
    final antes = await _cfg.carregar();
    if (!context.mounted) return;
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => _cfg.estudo(fase)));
    if (!mounted) return;
    final depois = await _cfg.carregar();
    if (!mounted) return;
    setState(() => _concluidas = depois);
    _carregarPontuacao();
    _comemorar(antes, depois);
  }

  /// Toca o efeito se voltou com um tema a mais concluído: festa se foi o
  /// último, faísca no caminho nos outros casos.
  void _comemorar(List<String> antes, List<String> depois) {
    final fases = _cfg.fases;
    var novo = -1;
    for (var i = 0; i < fases.length; i++) {
      if (depois.contains(fases[i].chave) && !antes.contains(fases[i].chave)) novo = i;
    }
    if (novo < 0) return;
    final tudo = fases.every((f) => depois.contains(f.chave));
    setState(() {
      _modo = tudo ? _Efeito.festa : _Efeito.faisca;
      _idxEfeito = novo;
    });
    _efeito.forward(from: 0);
  }

  Future<void> _abrirColecao(BuildContext context) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => _cfg.colecao()));
    if (mounted) { _carregar(); _carregarPontuacao(); }
  }

  Future<void> _reiniciarAventura(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reiniciar aventura?'),
        content: Text(_cfg.textoReiniciar),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Reiniciar')),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await _cfg.reiniciar();
    if (mounted) setState(() => _concluidas = const []);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Aventura reiniciada!')));
    }
  }

  Future<void> _iniciarJogo(BuildContext context) async {
    final concluidas = await _cfg.carregar();
    final idx = _cfg.fases.indexWhere((t) => !concluidas.contains(t.chave));
    final inicio = idx < 0 ? 0 : idx;
    if (!context.mounted) return;
    _abrirTema(context, _cfg.fases[inicio]);
  }

  /// Escala do anel `i` neste instante do efeito (1 = normal).
  double _escala(int i) {
    if (_modo == _Efeito.nenhum) return 1;
    final t = _efeito.value * _kDuracaoEfeito;
    if (_modo == _Efeito.faisca) {
      return i == _idxEfeito ? 1 + 0.28 * math.sin(math.pi * _fase(t, 0, 0.35)) : 1;
    }
    final n = _cfg.fases.length;
    final t0 = 0.6 + 0.7 * (n <= 1 ? 0 : i / (n - 1));
    return 1 + 0.22 * math.sin(math.pi * _fase(t, t0, t0 + 0.3));
  }

  @override
  Widget build(BuildContext context) {
    final cfg = _cfg;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          LayoutBuilder(
            builder: (context, c) {
              final w = c.maxWidth;
              final h = c.maxHeight;
              final dW = math.max(w, h * cfg.fotoAspect);
              final dH = math.max(h, w / cfg.fotoAspect);
              final dx = (dW - w) / 2;
              final dy = (dH - h) / 2;
              final geo = TemasGeo(w: w, h: h, dW: dW, dH: dH, dx: dx, dy: dy);
              final n = cfg.fases.length;
              final centros = [for (var i = 0; i < n; i++) cfg.layout.centro(i, n, geo)];
              final area = cfg.layout.area(n, geo);
              final cores = [for (final f in cfg.fases) f.cor];
              return Stack(
                fit: StackFit.expand,
                children: [
                  Positioned(
                    left: -dx,
                    top: -dy,
                    width: dW,
                    height: dH,
                    child: Image.asset(
                      cfg.foto,
                      fit: BoxFit.fill,
                      filterQuality: FilterQuality.medium,
                      errorBuilder: (_, _, _) => const ColoredBox(color: Colors.black),
                    ),
                  ),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _CaminhoPainter(
                          fases: cfg.fases,
                          concluidas: _concluidas,
                          centros: centros,
                          anim: _efeito,
                          segmentoAtrasado: _modo == _Efeito.faisca ? _idxEfeito : -1,
                        ),
                      ),
                    ),
                  ),
                  for (final (i, fase) in cfg.fases.indexed)
                    Positioned(
                      left: centros[i].dx - area.width / 2,
                      top: centros[i].dy - area.height / 2,
                      width: area.width,
                      height: area.height,
                      child: _FaixaTema(
                        key: ValueKey('tema_${fase.chave}'),
                        cor: fase.cor,
                        isProximo: fase.chave == _proximaChave,
                        isConcluida: _concluidas.contains(fase.chave),
                        efeito: _efeito,
                        escala: () => _escala(i),
                        onTap: () => _abrirTema(context, fase),
                      ),
                    ),
                  if (_modo != _Efeito.nenhum)
                    Positioned.fill(
                      key: ValueKey('efeito_${_modo.name}'),
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: _EfeitoPainter(
                            anim: _efeito,
                            modo: _modo,
                            centros: centros,
                            cores: cores,
                            idx: _idxEfeito,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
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
                    child: Icon(Icons.arrow_back_rounded, color: Colors.white, size: 28),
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
                  onFechou: _carregarPontuacao,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Text(
                      '🪙 $_moedas · Nv ${ProgressoRepository.nivelDe(_xp)}',
                      style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _BotaoTemas(
                        icon: Icons.undo_rounded,
                        texto: 'VOLTAR ${cfg.nome}',
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 10),
                      _BotaoTemas(
                        icon: Icons.refresh_rounded,
                        texto: 'REINICIAR AVENTURA',
                        onTap: () => _reiniciarAventura(context),
                      ),
                      const SizedBox(width: 10),
                      _BotaoTemas(
                        icon: Icons.home_rounded,
                        texto: 'VOLTAR INÍCIO',
                        onTap: () => Navigator.of(context).popUntil((r) => r.isFirst),
                      ),
                      const SizedBox(width: 10),
                      _BotaoTemas(
                        texto: 'COLEÇÃO',
                        emoji: cfg.emojiColecao,
                        onTap: () => _abrirColecao(context),
                      ),
                      const SizedBox(width: 10),
                      _BotaoTemas(
                        icon: Icons.play_arrow_rounded,
                        texto: _rotuloIniciar,
                        fundo: Colors.white,
                        letra: AppColors.bg,
                        onTap: () => _iniciarJogo(context),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FaixaTema extends StatelessWidget {
  const _FaixaTema({
    super.key,
    required this.cor,
    required this.onTap,
    required this.efeito,
    required this.escala,
    this.isProximo = false,
    this.isConcluida = false,
  });

  final Color cor;
  final VoidCallback onTap;
  final bool isProximo;
  final bool isConcluida;
  final Animation<double> efeito;
  final double Function() escala;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashColor: cor.withValues(alpha: 0.35),
        highlightColor: cor.withValues(alpha: 0.15),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const SizedBox.expand(),
            Center(
              child: AnimatedBuilder(
                animation: efeito,
                child: _AnelTema(cor: cor, isProximo: isProximo, isConcluida: isConcluida),
                builder: (_, anel) => Transform.scale(scale: escala(), child: anel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnelTema extends StatefulWidget {
  const _AnelTema({required this.cor, this.isProximo = false, this.isConcluida = false});

  final Color cor;
  final bool isProximo;
  final bool isConcluida;

  @override
  State<_AnelTema> createState() => _AnelTemaState();
}

class _AnelTemaState extends State<_AnelTema> with SingleTickerProviderStateMixin {
  late final AnimationController _pulso;

  @override
  void initState() {
    super.initState();
    // Cria o controlador sempre (mesmo sem pulsar): evita inicializar o
    // `late final` no dispose, o que quebra em testes (elemento desativado).
    _pulso = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    if (widget.isProximo) _pulso.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant _AnelTema oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isProximo && !oldWidget.isProximo) {
      _pulso.repeat(reverse: true);
    } else if (!widget.isProximo && oldWidget.isProximo) {
      _pulso.stop();
      _pulso.value = 0;
    }
  }

  @override
  void dispose() {
    _pulso.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cor = widget.cor;
    if (!widget.isProximo) {
      return Container(
        width: 72,
        height: 24,
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(Radius.elliptical(360, 120)),
          gradient: RadialGradient(
            radius: 0.95,
            colors: widget.isConcluida
                ? [cor.withValues(alpha: 0.12), cor.withValues(alpha: 0.45)]
                : [Colors.white.withValues(alpha: 0.02), Colors.black.withValues(alpha: 0.28)],
          ),
          border: Border.all(
            color: widget.isConcluida ? cor : Colors.white.withValues(alpha: 0.5),
            width: widget.isConcluida ? 2.6 : 2.0,
          ),
          boxShadow: widget.isConcluida
              ? [BoxShadow(color: cor.withValues(alpha: 0.55), blurRadius: 14, spreadRadius: 1)]
              : null,
        ),
      );
    }
    return AnimatedBuilder(
      animation: _pulso,
      builder: (_, _) {
        final pulso = 0.5 + 0.5 * _pulso.value;
        return Container(
          width: 78,
          height: 26,
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.elliptical(360, 120)),
            gradient: RadialGradient(
              radius: 0.95,
              colors: [cor.withValues(alpha: 0.08), cor.withValues(alpha: 0.38)],
              stops: const [0.35, 1.0],
            ),
            border: Border.all(color: Color.lerp(Colors.white, cor, pulso)!, width: 2.2 + 1.2 * pulso),
            boxShadow: [
              BoxShadow(color: cor.withValues(alpha: 0.45), blurRadius: 14, spreadRadius: 1),
              BoxShadow(
                color: cor.withValues(alpha: 0.22 + 0.35 * pulso),
                blurRadius: 10 + 14 * pulso,
                spreadRadius: 1 + 2 * pulso,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BotaoTemas extends StatelessWidget {
  const _BotaoTemas({
    required this.texto,
    required this.onTap,
    this.icon,
    this.emoji,
    this.fundo = const Color(0x8C000000),
    this.letra = Colors.white,
  });

  final String texto;
  final VoidCallback onTap;
  final IconData? icon;
  final String? emoji;
  final Color fundo;
  final Color letra;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: fundo,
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
              if (icon != null) Icon(icon, color: letra, size: 18),
              if (emoji != null) Text(emoji!, style: TextStyle(fontSize: 16, color: letra)),
              if (icon != null || emoji != null) const SizedBox(width: 8),
              Text(
                texto,
                style: TextStyle(color: letra, fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 0.3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── desenho ─────────────────────────

const Color _kCiano = Color(0xFF3DF5E4);

double _fase(double t, double a, double b) => ((t - a) / (b - a)).clamp(0.0, 1.0);

double _suave(double x) => 0.5 - 0.5 * math.cos(math.pi * x);

double _sai(double x) => 1 - math.pow(1 - x, 3).toDouble();

void _trecho(Canvas canvas, Offset a, Offset b, bool aceso) {
  if (aceso) {
    canvas.drawLine(a, b, Paint()..color = _kCiano.withValues(alpha: 0.25)..strokeWidth = 14..strokeCap = StrokeCap.round);
    canvas.drawLine(a, b, Paint()..color = _kCiano..strokeWidth = 5..strokeCap = StrokeCap.round);
  } else {
    canvas.drawLine(a, b, Paint()..color = Colors.white.withValues(alpha: 0.22)..strokeWidth = 3..strokeCap = StrokeCap.round);
  }
}

/// Faísca de 4 pontas com halo da cor `cor`.
void _brilho(Canvas canvas, Offset c, double r, Color cor, double alfa, double giro) {
  if (alfa <= 0 || r <= 0.5) return;
  canvas.drawCircle(
    c,
    r,
    Paint()
      ..color = cor.withValues(alpha: 0.6 * alfa)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.6),
  );
  final p = Path();
  for (var k = 0; k < 8; k++) {
    final ang = giro + k * math.pi / 4;
    final rr = k.isEven ? r : r * 0.3;
    final pt = Offset(c.dx + rr * math.cos(ang), c.dy + rr * math.sin(ang));
    if (k == 0) {
      p.moveTo(pt.dx, pt.dy);
    } else {
      p.lineTo(pt.dx, pt.dy);
    }
  }
  p.close();
  canvas.drawPath(p, Paint()..color = Colors.white.withValues(alpha: alfa));
}

/// Anel de luz que se abre em volta de `c` (elipse, como os anéis dos temas).
void _onda(Canvas canvas, Offset c, double f, Color cor, Size de, Size ate) {
  if (f <= 0 || f >= 1) return;
  final k = _sai(f);
  final w = de.width + (ate.width - de.width) * k;
  final h = de.height + (ate.height - de.height) * k;
  canvas.drawOval(
    Rect.fromCenter(center: c, width: w, height: h),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2 * (1 - 0.5 * f)
      ..color = cor.withValues(alpha: 0.9 * (1 - f)),
  );
}

void _estouro(Canvas canvas, Offset c, double f, Color cor, {int n = 8, double raio = 46}) {
  if (f <= 0 || f >= 1) return;
  for (var k = 0; k < n; k++) {
    final ang = 2 * math.pi * k / n + 0.35 * math.sin(k * 2.7);
    final dist = raio * _sai(f) * (0.85 + 0.25 * ((k * 5) % 3) / 2);
    final p = Offset(c.dx + dist * math.cos(ang), c.dy + dist * math.sin(ang) * 0.8);
    _brilho(canvas, p, 7 * (1 - f) + 2.5, k.isOdd ? cor : Colors.white, 1 - f * f, f * 2.5);
  }
}

/// Ponto a `f` (0 a 1) do caminho que passa pelos `pts`, na ordem.
Offset _naPolilinha(List<Offset> pts, double f) {
  var total = 0.0;
  for (var i = 0; i < pts.length - 1; i++) {
    total += (pts[i + 1] - pts[i]).distance;
  }
  var resta = total * f;
  for (var i = 0; i < pts.length - 1; i++) {
    final seg = (pts[i + 1] - pts[i]).distance;
    if (resta <= seg || i == pts.length - 2) {
      return Offset.lerp(pts[i], pts[i + 1], seg == 0 ? 0 : (resta / seg).clamp(0.0, 1.0))!;
    }
    resta -= seg;
  }
  return pts.last;
}

/// Caminho entre os anéis: o trecho `i` fica aceso quando o tema `i` foi
/// concluído. Durante a faísca, o trecho `segmentoAtrasado` só acende quando
/// ela chega (quem o acende antes é o [_EfeitoPainter]).
class _CaminhoPainter extends CustomPainter {
  _CaminhoPainter({
    required this.fases,
    required this.concluidas,
    required this.centros,
    required this.anim,
    required this.segmentoAtrasado,
  }) : super(repaint: anim);

  final List<TemaFase> fases;
  final List<String> concluidas;
  final List<Offset> centros;
  final Animation<double> anim;
  final int segmentoAtrasado;

  @override
  void paint(Canvas canvas, Size size) {
    final antesDaChegada = anim.value * _kDuracaoEfeito < _kChegadaFaisca;
    for (var i = 0; i < fases.length - 1; i++) {
      var aceso = concluidas.contains(fases[i].chave);
      if (i == segmentoAtrasado && antesDaChegada) aceso = false;
      _trecho(canvas, centros[i], centros[i + 1], aceso);
    }
  }

  @override
  bool shouldRepaint(covariant _CaminhoPainter old) =>
      old.concluidas != concluidas ||
      old.segmentoAtrasado != segmentoAtrasado ||
      old.fases != fases ||
      !_mesmosCentros(old.centros, centros);
}

/// Uma peça de confete da festa.
class _Peca {
  const _Peca({
    required this.ang,
    required this.vel,
    required this.giro,
    required this.giroVel,
    required this.larg,
    required this.alt,
    required this.cor,
  });

  final double ang;
  final double vel;
  final double giro;
  final double giroVel;
  final double larg;
  final double alt;
  final Color cor;
}

bool _mesmosCentros(List<Offset> a, List<Offset> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Faísca (um tema concluído: estouro no anel, faísca até o próximo, duas
/// ondas ao chegar) ou festa (último tema: confete saindo do anel, ondas de
/// luz e uma faísca percorrendo o caminho inteiro).
class _EfeitoPainter extends CustomPainter {
  _EfeitoPainter({
    required this.anim,
    required this.modo,
    required this.centros,
    required this.cores,
    required this.idx,
  }) : super(repaint: anim);

  final Animation<double> anim;
  final _Efeito modo;
  final List<Offset> centros;
  final List<Color> cores;
  final int idx;

  static const _anel = Size(78, 26);

  /// Peças de confete: ângulo, velocidade, giro, tamanho e cor de cada uma,
  /// sorteados com semente fixa (o mesmo desenho a cada quadro).
  static final List<_Peca> _pecas = () {
    final r = math.Random(7);
    return [
      for (var k = 0; k < 46; k++)
        _Peca(
          ang: -math.pi * (20 + r.nextDouble() * 140) / 180,
          vel: 260 + r.nextDouble() * 300,
          giro: r.nextDouble() * 6.3,
          giroVel: (r.nextDouble() - 0.5) * 16,
          larg: 5 + r.nextDouble() * 3,
          alt: 9 + r.nextDouble() * 5,
          cor: AppColors.confete[k % AppColors.confete.length],
        ),
    ];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    if (centros.isEmpty || idx >= centros.length) return;
    final t = anim.value * _kDuracaoEfeito;
    if (modo == _Efeito.faisca) {
      _faisca(canvas, t);
    } else if (modo == _Efeito.festa) {
      _festa(canvas, t);
    }
  }

  void _faisca(Canvas canvas, double t) {
    final a = centros[idx];
    _estouro(canvas, a, _fase(t, 0, 0.6), cores[idx]);
    if (idx + 1 >= centros.length) return;
    final b = centros[idx + 1];
    final fv = _suave(_fase(t, 0.35, _kChegadaFaisca));
    if (t >= 0.35 && t < _kChegadaFaisca) {
      _trecho(canvas, a, Offset.lerp(a, b, fv)!, true);
    }
    if (t >= 0.35 && t < _kChegadaFaisca + 0.05) {
      for (var k = 6; k >= 1; k--) {
        _brilho(canvas, Offset.lerp(a, b, math.max(0.0, fv - 0.035 * k))!, 5.5 - 0.6 * k, _kCiano, 0.9 - 0.12 * k, 0);
      }
      _brilho(canvas, Offset.lerp(a, b, fv)!, 13, _kCiano, 1, t * 6);
    }
    for (final t0 in const [_kChegadaFaisca, _kChegadaFaisca + 0.2]) {
      _onda(canvas, b, _fase(t, t0, t0 + 0.6), cores[idx + 1], _anel, const Size(190, 64));
    }
  }

  /// Confete saindo de `origem`: sobe, abre, cai com gravidade e some.
  void _confete(Canvas canvas, Offset origem, double tt) {
    if (tt <= 0) return;
    const arrasto = 1.7;
    const gravidade = 520.0;
    final e = 1 - math.exp(-arrasto * tt);
    final alfa = 1 - _fase(tt, 1.3, 2.3);
    if (alfa <= 0) return;
    for (final (k, p) in _pecas.indexed) {
      final x = origem.dx + p.vel * math.cos(p.ang) * e / arrasto + 7 * math.sin(5 * tt + k);
      final y = origem.dy +
          gravidade / arrasto * tt +
          (p.vel * math.sin(p.ang) - gravidade / arrasto) * e / arrasto;
      final alt = p.alt * (0.35 + 0.65 * math.cos(3 * tt + k).abs());
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.giro + p.giroVel * tt);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: p.larg, height: alt),
        Paint()..color = p.cor.withValues(alpha: alfa),
      );
      canvas.restore();
    }
  }

  void _festa(Canvas canvas, double t) {
    final c = centros[idx];
    _confete(canvas, c, t);
    for (final t0 in const [0.0, 0.18]) {
      _onda(canvas, c, _fase(t, t0, t0 + 0.7), cores[idx], _anel, const Size(240, 80));
    }
    final f = _fase(t, 0.4, 1.3);
    if (f > 0 && f < 1 && centros.length > 1) {
      final p = _naPolilinha(centros, _suave(f));
      for (var k = 6; k >= 1; k--) {
        _brilho(canvas, _naPolilinha(centros, math.max(0.0, _suave(f) - 0.03 * k)), 5.5 - 0.6 * k, _kCiano, 0.9 - 0.12 * k, 0);
      }
      _brilho(canvas, p, 12, _kCiano, 1, t * 5);
    }
  }

  @override
  bool shouldRepaint(covariant _EfeitoPainter old) =>
      old.modo != modo || old.idx != idx || !_mesmosCentros(old.centros, centros);
}
