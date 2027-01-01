import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/categoria.dart';
import '../../models/palavra.dart';
import '../../services/caca_recentes.dart';
import '../../services/fala.dart';
import '../../services/grade_caca.dart';
import '../../services/progresso_repository.dart';
import '../../theme/app_colors.dart';
import '../estudo/confete.dart';

/// Caça-palavras CLÁSSICO (PAISAGEM): tabuleiro claro, uma letra por casa.
///
/// A criança passa o dedo por cima da palavra e uma faixa colorida vai junto com
/// o dedo, sempre em linha reta; ou toca na primeira letra e depois na última.
/// O que ela vai juntando aparece escrito ao lado. Achou: a faixa fica na cor da
/// palavra, que é riscada na lista, e as letras pulam. Errou: a faixa some, sem
/// punir. A lâmpada dá a dica (1º toque: a primeira letra; 2º: a mãozinha
/// mostra a palavra), e no primeiro jogo a mãozinha ensina sozinha.
///
/// Fácil 6x6 (3 palavras, só E/S), médio 7x7 (4 palavras, +diagonais para
/// frente), difícil 8x8 (5 palavras, 8 direções).
class CacaClassicaScreen extends StatefulWidget {
  const CacaClassicaScreen({
    super.key,
    required this.titulo,
    required this.tema,
    required this.nivel,
    this.candidatas,
    this.seed,
  });

  final String titulo;
  final Categoria tema;
  final Nivel nivel;

  /// Pool explícito (só testes usam; o menu passa null e vale o banco).
  final List<Palavra>? candidatas;

  /// Semente da primeira rodada (só testes usam; "Nova caçada" é aleatória).
  final int? seed;

  @override
  State<CacaClassicaScreen> createState() => _CacaClassicaScreenState();
}

class _CacaClassicaScreenState extends State<CacaClassicaScreen>
    with TickerProviderStateMixin {
  static const _chaveTutorial = 'caca_tutorial_v1';

  static const _paisagem = [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ];

  late int _tamanho;
  late Set<Direcao> _direcoes;
  late int _nPalavras;
  late List<Palavra> _pool;
  late GradeCaca _grade;
  List<String> _recentes = [];
  final _achadas = <String>{};

  /// Faixa do dedo. Fica fora do setState: mexer o dedo redesenha só a faixa e
  /// as letras que entram ou saem dela, não a tela inteira.
  final _faixa = ValueNotifier<Faixa?>(null);
  int? _dedo; // só o primeiro dedo desenha (a mão apoiada não atrapalha)
  Pos? _ancora;
  Pos? _espera; // 1ª letra tocada, esperando o toque na última
  Offset? _toqueDaUltima; // se este toque virar arrasto, é uma palavra nova

  late final AnimationController _some; // a faixa errada desaparecendo
  late final AnimationController _pulo; // as letras da palavra achada pulando
  late final AnimationController _dica; // a letra que pisca ou a mãozinha
  PalavraEscondida? _ultimaAchada;
  PalavraEscondida? _palavraDica;
  bool _dicaMostraTudo = false;
  Future<void> _gravando = Future.value();
  int _moedas = 0;
  int _xp = 0;
  int _moedasRodada = 0;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations(_paisagem);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _tamanho = tamanhoParaNivel(widget.nivel);
    _direcoes = direcoesParaNivel(widget.nivel);
    _nPalavras = nPalavrasParaNivel(widget.nivel);
    _some = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
      value: 1,
    );
    _pulo = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _dica = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _pool = widget.candidatas ?? palavrasParaCaca(widget.tema, widget.nivel);
    _grade = _montar(widget.seed == null ? Random() : Random(widget.seed!));
    _carregarPontuacao();
    _sincronizarMemoria();
  }

  /// Monta a grade tirando as palavras das últimas rodadas (memória).
  GradeCaca _montar(Random rng) => gerarGrade(
    aplicarRecentes(_pool, _recentes, _nPalavras),
    tamanho: _tamanho,
    direcoes: _direcoes,
    nPalavras: _nPalavras,
    rng: rng,
  );

  List<String> _textosDaGrade() => [for (final e in _grade.escondidas) e.texto];

  /// Carrega a memória e, se houver recentes, refaz a primeira grade sem
  /// elas; depois guarda as palavras da rodada. Com memória vazia (testes,
  /// 1º uso) mantém a grade inicial — determinística com a semente.
  Future<void> _sincronizarMemoria() async {
    final recentes = await CacaRecentes.carregar(widget.tema, widget.nivel);
    if (!mounted) return;
    if (recentes.isNotEmpty) {
      setState(() {
        _recentes = recentes;
        _grade = _montar(Random());
      });
    }
    unawaited(
      CacaRecentes.guardar(widget.tema, widget.nivel, _textosDaGrade()),
    );
    await _ensinarNoPrimeiroJogo();
  }

  /// Só na primeira vez: a mãozinha acha uma palavra para a criança ver como é.
  Future<void> _ensinarNoPrimeiroJogo() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted || prefs.getBool(_chaveTutorial) == true) return;
    unawaited(prefs.setBool(_chaveTutorial, true));
    if (_grade.escondidas.isEmpty || _dedo != null) return;
    _mostrarDica(_grade.escondidas.first, tudo: true);
  }

  Future<void> _carregarPontuacao() async {
    final moedas = await ProgressoRepository.moedas();
    final xp = await ProgressoRepository.xp();
    if (mounted) {
      setState(() {
        _moedas = moedas;
        _xp = xp;
      });
    }
  }

  /// Pontos da palavra: mesma conta da tela antiga (2 por sílaba além da 1ª).
  int _pontosDe(String texto) {
    for (final p in _pool) {
      if (p.texto == texto) return (2 * (p.nivelSilabas - 1)).clamp(1, 999);
    }
    return 1;
  }

  PalavraEscondida? get _proxima {
    for (final e in _grade.escondidas) {
      if (!_achadas.contains(e.texto)) return e;
    }
    return null;
  }

  void _falarPrimeira() {
    final p = _proxima;
    if (p != null) unawaited(Fala.instance.falar(p.texto));
  }

  /// Cor da palavra: a mesma na faixa e na lista.
  Color _corDe(PalavraEscondida e) =>
      AppColors.confete[_grade.escondidas.indexOf(e) %
          AppColors.confete.length];

  // ── dica ──
  void _pedirDica() {
    final p = _proxima;
    if (p == null) return;
    // 2º toque na mesma palavra: mostra ela inteira.
    _mostrarDica(p, tudo: identical(p, _palavraDica) && !_dicaMostraTudo);
    unawaited(Fala.instance.falar(p.texto));
  }

  void _mostrarDica(PalavraEscondida p, {required bool tudo}) {
    setState(() {
      _palavraDica = p;
      _dicaMostraTudo = tudo;
    });
    _dica.forward(from: 0);
  }

  // ── o dedo ──
  Pos _posDe(Offset local, double lado) {
    final cel = lado / _tamanho;
    return Pos(
      (local.dy / cel).floor().clamp(0, _tamanho - 1),
      (local.dx / cel).floor().clamp(0, _tamanho - 1),
    );
  }

  /// Faixa da âncora até onde o dedo está (em casas).
  Faixa _faixaAte(Pos ancora, Offset local, double lado) {
    final cel = lado / _tamanho;
    final dr = local.dy / cel - (ancora.r + 0.5);
    final dc = local.dx / cel - (ancora.c + 0.5);
    final trecho = normalizarArrasto(
      ancora,
      dr,
      dc,
      direcoesDoDedo(_direcoes),
      tamanho: _tamanho,
    );
    if (trecho.length < 2) return Faixa(trecho, 0);
    // A ponta acompanha o dedo, sem passar de meia casa da última letra.
    final d = Direcao(trecho[1].r - ancora.r, trecho[1].c - ancora.c);
    final passos = (dr * d.dr + dc * d.dc) / (d.dr * d.dr + d.dc * d.dc);
    final n = trecho.length - 1;
    return Faixa(trecho, passos.clamp(n - 0.5, n + 0.25).toDouble());
  }

  void _mostrarFaixa(Faixa nova) {
    final antes = _faixa.value?.trecho.length ?? 0;
    _faixa.value = nova;
    if (nova.trecho.length != antes) HapticFeedback.selectionClick();
  }

  void _encostou(PointerDownEvent e, double lado) {
    if (_dedo != null) return;
    _dedo = e.pointer;
    _some.value = 1;
    if (_dica.isAnimating) _dica.value = 1;
    // Veio de um toque na 1ª letra? Se a de agora está na mesma linha, é a última.
    final espera = _espera;
    _espera = null;
    _toqueDaUltima = null;
    if (espera != null) {
      final p = _posDe(e.localPosition, lado);
      final reta = normalizarArrasto(
        espera,
        (p.r - espera.r).toDouble(),
        (p.c - espera.c).toDouble(),
        direcoesDoDedo(_direcoes),
        tamanho: _tamanho,
      );
      if (reta.length > 1 && reta.last == p) {
        _ancora = espera;
        _toqueDaUltima = e.localPosition;
        _mostrarFaixa(Faixa(reta, reta.length - 1.0));
        return;
      }
    }
    _ancora = _posDe(e.localPosition, lado);
    _mostrarFaixa(Faixa([_ancora!], 0));
  }

  void _moveu(PointerMoveEvent e, double lado) {
    if (e.pointer != _dedo || _ancora == null) return;
    final toque = _toqueDaUltima;
    if (toque != null) {
      // Tremida do dedo no toque da última letra: ainda é toque. Andou mais de
      // meia casa: a criança está arrastando outra palavra, a partir daqui.
      if ((e.localPosition - toque).distance < lado / _tamanho * 0.6) return;
      _ancora = _posDe(toque, lado);
      _toqueDaUltima = null;
    }
    final ancora = _ancora!;
    _mostrarFaixa(_faixaAte(ancora, e.localPosition, lado));
  }

  void _cancelou(PointerCancelEvent e) {
    if (e.pointer != _dedo) return;
    _dedo = null;
    _ancora = null;
    _faixa.value = null;
  }

  void _soltou(PointerUpEvent e) {
    if (e.pointer != _dedo) return;
    _dedo = null;
    final ancora = _ancora;
    final trecho = _faixa.value?.trecho ?? const <Pos>[];
    _ancora = null;
    if (ancora == null || trecho.isEmpty) return;
    if (trecho.length == 1) {
      // Só um toque: a letra fica marcada, esperando a última.
      _espera = ancora;
      return;
    }
    final achou = conferirSelecao(trecho, _grade.escondidas);
    if (achou == null || _achadas.contains(achou.texto)) {
      // Errou ou já achada: a faixa se desfaz, sem punir.
      _faixa.value = Faixa(trecho, trecho.length - 1.0);
      _some.reverse(from: 1).whenComplete(() {
        if (mounted && _dedo == null && _espera == null) _faixa.value = null;
      });
      return;
    }
    _achou(achou);
  }

  void _achou(PalavraEscondida achou) {
    final pontos = _pontosDe(achou.texto);
    HapticFeedback.mediumImpact();
    unawaited(Fala.instance.falar(achou.texto));
    _faixa.value = null;
    setState(() {
      _achadas.add(achou.texto);
      _ultimaAchada = achou;
      _palavraDica = null;
      _moedas += pontos;
      _xp += pontos;
      _moedasRodada += pontos;
    });
    _pulo.forward(from: 0);
    // A tela responde na hora; a gravação vai atrás, uma de cada vez.
    _gravando = _gravando.then(
      (_) => ProgressoRepository.registrarAcerto(pontos),
    );
    if (_achadas.length >= _grade.escondidas.length) {
      unawaited(_fimDeRodada());
    }
  }

  Future<void> _fimDeRodada() async {
    // A última palavra termina de pular antes da festa.
    await _pulo.forward().orCancel.catchError((_) {});
    await _gravando;
    // Saiu ou já pediu outra caçada enquanto as letras pulavam.
    if (!mounted || _achadas.length < _grade.escondidas.length) return;
    unawaited(Fala.instance.falar('Você achou todas! Parabéns!'));
    final deNovo = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Stack(
        children: [
          Center(
            child: AlertDialog(
              scrollable: true,
              icon: const Text('🎉', style: TextStyle(fontSize: 44)),
              title: const Text('Você achou todas!'),
              content: Text(
                '+$_moedasRodada moedas nesta caçada! Quer procurar de novo?',
                textAlign: TextAlign.center,
              ),
              actionsAlignment: MainAxisAlignment.center,
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Sair'),
                ),
                FilledButton.icon(
                  onPressed: () => Navigator.pop(ctx, true),
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Nova caçada'),
                ),
              ],
            ),
          ),
          const Positioned.fill(child: ConfeteBurst(muito: true)),
        ],
      ),
    );
    if (!mounted) return;
    if (deNovo == true) {
      _novaCacada();
    } else {
      Navigator.of(context).pop();
    }
  }

  void _novaCacada() {
    unawaited(_novaCacadaComMemoria());
  }

  /// Nova rodada evitando as palavras recém-usadas (memória por tema/nível;
  /// se faltar palavra, libera as mais antigas primeiro).
  Future<void> _novaCacadaComMemoria() async {
    final recentes = await CacaRecentes.carregar(widget.tema, widget.nivel);
    if (!mounted) return;
    setState(() {
      _recentes = recentes;
      _grade = _montar(Random());
      _achadas.clear();
      _ancora = null;
      _espera = null;
      _dedo = null;
      _ultimaAchada = null;
      _palavraDica = null;
      _moedasRodada = 0;
    });
    _faixa.value = null;
    unawaited(
      CacaRecentes.guardar(widget.tema, widget.nivel, _textosDaGrade()),
    );
  }

  @override
  void dispose() {
    _faixa.dispose();
    _some.dispose();
    _pulo.dispose();
    _dica.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setPreferredOrientations(_paisagem);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/caca/caca_fundo.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const ColoredBox(color: Colors.black),
            ),
          ),
          Positioned.fill(
            child: ColoredBox(color: Colors.black.withValues(alpha: 0.5)),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: LayoutBuilder(
                builder: (context, c) {
                  // O tabuleiro usa a altura toda: casa maior, dedo mais certeiro.
                  final lado = min(c.maxHeight, c.maxWidth * 0.55);
                  return Row(
                    children: [
                      Align(
                        alignment: Alignment.topLeft,
                        child: _BotaoCaca(
                          icon: Icons.arrow_back_rounded,
                          onTap: () => Navigator.of(context).pop(),
                          tooltip: 'Voltar',
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: lado,
                        height: lado,
                        child: _tabuleiro(lado),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: _painel()),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabuleiro(double ladoFora) {
    const moldura = 5.0;
    final lado = ladoFora - moldura * 2;
    final cel = lado / _tamanho;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.tabuleiro,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.tabuleiroBorda, width: 3),
        boxShadow: const [
          BoxShadow(
            color: Color(0x80000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(moldura),
        child: Listener(
          key: const Key('caca-grade'),
          behavior: HitTestBehavior.opaque,
          onPointerDown: (e) => _encostou(e, lado),
          onPointerMove: (e) => _moveu(e, lado),
          onPointerUp: _soltou,
          onPointerCancel: _cancelou,
          child: Stack(
            children: [
              // Ordem: casas, faixas, letras (sempre por cima da cor), mãozinha.
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(painter: _CasasPainter(_tamanho)),
                ),
              ),
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _FaixasPainter(
                      tamanho: _tamanho,
                      achadas: [
                        for (final e in _grade.escondidas)
                          if (_achadas.contains(e.texto))
                            (e.celulas, _corDe(e)),
                      ],
                      faixa: _faixa,
                      some: _some,
                    ),
                  ),
                ),
              ),
              if (_palavraDica != null) _camadaDica(mao: false),
              Positioned.fill(
                child: RepaintBoundary(
                  child: MediaQuery.withNoTextScaling(child: _letras(cel)),
                ),
              ),
              if (_palavraDica != null) _camadaDica(mao: true),
            ],
          ),
        ),
      ),
    );
  }

  /// A dica tem duas camadas: a cor embaixo das letras e a mãozinha em cima.
  Widget _camadaDica({required bool mao}) {
    return Positioned.fill(
      child: IgnorePointer(
        child: CustomPaint(
          key: Key(mao ? 'caca-dica' : 'caca-dica-cor'),
          painter: _DicaPainter(
            tamanho: _tamanho,
            celulas: _palavraDica!.celulas,
            tudo: _dicaMostraTudo,
            tempo: _dica,
            estiloMao: mao ? Theme.of(context).textTheme.bodyMedium : null,
          ),
        ),
      ),
    );
  }

  Widget _letras(double cel) {
    final pulando = _ultimaAchada?.celulas ?? const <Pos>[];
    return Column(
      children: [
        for (var r = 0; r < _tamanho; r++)
          Expanded(
            child: Row(
              children: [
                for (var c = 0; c < _tamanho; c++)
                  Expanded(
                    child: _Letra(
                      key: Key('caca-cel-$r-$c'),
                      letra: _grade.celulas[r][c],
                      pos: Pos(r, c),
                      tamanho: (cel * 0.6).clamp(15.0, 44.0),
                      faixa: _faixa,
                      pulo: _pulo,
                      ordemPulo: pulando.indexOf(Pos(r, c)),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _painel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.titulo,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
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
          ],
        ),
        const SizedBox(height: 6),
        // O que o dedo está juntando; sem dedo, o placar.
        SizedBox(
          height: 32,
          child: ValueListenableBuilder(
            valueListenable: _faixa,
            builder: (_, f, _) {
              final letras = f == null
                  ? ''
                  : f.trecho.map((p) => _grade.celulas[p.r][p.c]).join();
              return Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: letras.isEmpty
                      ? Text(
                          'ACHE AS PALAVRAS '
                          '(${_achadas.length}/${_grade.escondidas.length})',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        )
                      : Container(
                          key: const Key('caca-formando'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.tabuleiroDedo,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            letras,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              letterSpacing: 3,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              for (final e in _grade.escondidas)
                _ItemLista(
                  texto: e.texto,
                  cor: _corDe(e),
                  achada: _achadas.contains(e.texto),
                  onTap: () => unawaited(Fala.instance.falar(e.texto)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            _BotaoCaca(
              icon: Icons.volume_up_rounded,
              onTap: _falarPrimeira,
              tooltip: 'Ouvir palavra',
            ),
            const SizedBox(width: 8),
            _BotaoCaca(
              icon: Icons.lightbulb_rounded,
              cor: AppColors.bauOuro,
              onTap: _pedirDica,
              tooltip: 'Dica',
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _BotaoCacaTexto(
                icon: Icons.refresh_rounded,
                texto: 'NOVA CAÇADA',
                onTap: _novaCacada,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Faixa do dedo: as letras cobertas e a ponta, em passos a partir da primeira
/// (com fração, para deslizar junto com o dedo em vez de pular de casa em casa).
class Faixa {
  const Faixa(this.trecho, this.ponta);

  final List<Pos> trecho;
  final double ponta;
}

/// As casas do tabuleiro (não mudam durante a rodada).
class _CasasPainter extends CustomPainter {
  const _CasasPainter(this.tamanho);

  final int tamanho;

  @override
  void paint(Canvas canvas, Size size) {
    final cel = size.width / tamanho;
    final tinta = Paint()..color = AppColors.tabuleiroCasa;
    for (var r = 0; r < tamanho; r++) {
      for (var c = 0; c < tamanho; c++) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(c * cel + 1.5, r * cel + 1.5, cel - 3, cel - 3),
            Radius.circular(cel * 0.2),
          ),
          tinta,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_CasasPainter old) => old.tamanho != tamanho;
}

Offset _centro(Pos p, double cel) =>
    Offset((p.c + 0.5) * cel, (p.r + 0.5) * cel);

/// Traço grosso de pontas redondas: a "caneta marca-texto".
void _marcaTexto(Canvas canvas, Offset a, Offset b, double cel, Color cor) {
  final tinta = Paint()
    ..color = cor
    ..strokeWidth = cel * 0.8
    ..strokeCap = StrokeCap.round;
  // Sem comprimento, o drawLine não desenha a ponta redonda em todo aparelho.
  if ((b - a).distance < 0.5) {
    canvas.drawCircle(a, cel * 0.4, tinta);
  } else {
    canvas.drawLine(a, b, tinta);
  }
}

class _FaixasPainter extends CustomPainter {
  _FaixasPainter({
    required this.tamanho,
    required this.achadas,
    required this.faixa,
    required this.some,
  }) : super(repaint: Listenable.merge([faixa, some]));

  final int tamanho;
  final List<(List<Pos>, Color)> achadas;
  final ValueNotifier<Faixa?> faixa;
  final Animation<double> some;

  @override
  void paint(Canvas canvas, Size size) {
    final cel = size.width / tamanho;
    for (final (cels, cor) in achadas) {
      _marcaTexto(
        canvas,
        _centro(cels.first, cel),
        _centro(cels.last, cel),
        cel,
        cor.withValues(alpha: 0.6),
      );
    }
    final f = faixa.value;
    if (f == null) return;
    final a = _centro(f.trecho.first, cel);
    var b = a;
    if (f.trecho.length > 1) {
      final passo = _centro(f.trecho[1], cel) - a;
      b = a + passo * f.ponta;
    }
    _marcaTexto(
      canvas,
      a,
      b,
      cel,
      AppColors.tabuleiroDedo.withValues(alpha: 0.5 * some.value),
    );
  }

  @override
  bool shouldRepaint(_FaixasPainter old) =>
      old.tamanho != tamanho || old.achadas.length != achadas.length;
}

/// Dica: um anel pulsando na primeira letra, ou a mãozinha percorrendo a palavra.
class _DicaPainter extends CustomPainter {
  _DicaPainter({
    required this.tamanho,
    required this.celulas,
    required this.tudo,
    required this.tempo,
    this.estiloMao,
  }) : super(repaint: tempo);

  final int tamanho;
  final List<Pos> celulas;
  final bool tudo;
  final Animation<double> tempo;

  /// Preenchido = desenha só a mãozinha; null = só a cor.
  final TextStyle? estiloMao;

  @override
  void paint(Canvas canvas, Size size) {
    final t = tempo.value;
    if (t <= 0 || t >= 1) return;
    final cel = size.width / tamanho;
    final a = _centro(celulas.first, cel);
    // Entra e sai suave.
    final forca = (min(t, 1 - t) * 8).clamp(0.0, 1.0);
    final estilo = estiloMao;
    if (!tudo) {
      if (estilo != null) return;
      final onda = sin(t * 3 * pi).abs();
      canvas.drawCircle(
        a,
        cel * (0.42 + 0.14 * onda),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = cel * 0.12
          ..color = AppColors.danger.withValues(alpha: forca),
      );
      return;
    }
    final anda = Curves.easeInOut.transform(((t - 0.12) / 0.7).clamp(0.0, 1.0));
    final b = Offset.lerp(a, _centro(celulas.last, cel), anda)!;
    if (estilo == null) {
      _marcaTexto(
        canvas,
        a,
        b,
        cel,
        AppColors.bauOuro.withValues(alpha: 0.7 * forca),
      );
      return;
    }
    final mao = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: '👆',
        style: estilo.copyWith(fontSize: cel * 0.95),
      ),
    )..layout();
    if (forca > 0.3) {
      mao.paint(canvas, b + Offset(-mao.width * 0.42, cel * 0.05));
    }
    mao.dispose();
  }

  @override
  bool shouldRepaint(_DicaPainter old) =>
      old.celulas != celulas || old.tudo != tudo;
}

/// Uma letra: cresce enquanto está na faixa e pula quando a palavra é achada.
class _Letra extends StatelessWidget {
  const _Letra({
    super.key,
    required this.letra,
    required this.pos,
    required this.tamanho,
    required this.faixa,
    required this.pulo,
    required this.ordemPulo,
  });

  final String letra;
  final Pos pos;
  final double tamanho;
  final ValueNotifier<Faixa?> faixa;
  final Animation<double> pulo;

  /// Lugar na palavra recém-achada; -1 = não é dela.
  final int ordemPulo;

  @override
  Widget build(BuildContext context) {
    final texto = Center(
      child: Text(
        letra,
        style: TextStyle(
          color: AppColors.tabuleiroLetra,
          fontSize: tamanho,
          height: 1.1,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
    return ValueListenableBuilder(
      valueListenable: faixa,
      child: ordemPulo < 0
          ? texto
          : AnimatedBuilder(
              animation: pulo,
              child: texto,
              builder: (_, filho) {
                // Uma letra depois da outra, como uma onda.
                final t = ((pulo.value - ordemPulo * 0.07) / 0.5).clamp(
                  0.0,
                  1.0,
                );
                return Transform.translate(
                  offset: Offset(0, -sin(t * pi) * tamanho * 0.45),
                  child: filho,
                );
              },
            ),
      builder: (_, f, filho) => AnimatedScale(
        scale: f != null && f.trecho.contains(pos) ? 1.25 : 1,
        duration: const Duration(milliseconds: 90),
        child: filho,
      ),
    );
  }
}

/// Uma palavra da lista: toque fala a palavra; achada fica riscada e na cor da
/// faixa dela no tabuleiro.
class _ItemLista extends StatelessWidget {
  const _ItemLista({
    required this.texto,
    required this.cor,
    required this.achada,
    required this.onTap,
  });

  final String texto;
  final Color cor;
  final bool achada;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Material(
        color: achada ? cor : Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          key: Key('caca-lista-$texto'),
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Text(
              texto.toUpperCase(),
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: achada ? AppColors.tabuleiroLetra : Colors.white,
                fontSize: 19,
                letterSpacing: 1,
                fontWeight: FontWeight.w900,
                decoration: achada ? TextDecoration.lineThrough : null,
                decorationColor: AppColors.tabuleiroLetra.withValues(
                  alpha: 0.55,
                ),
                decorationThickness: 1.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Botão redondo translúcido (voltar / ouvir / dica).
class _BotaoCaca extends StatelessWidget {
  const _BotaoCaca({
    required this.icon,
    required this.onTap,
    required this.tooltip,
    this.cor = Colors.white,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.black.withValues(alpha: 0.6),
        shape: const CircleBorder(side: BorderSide(color: Colors.white24)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(9),
            child: Icon(icon, color: cor, size: 26),
          ),
        ),
      ),
    );
  }
}

/// Botão retangular translúcido (nova caçada).
class _BotaoCacaTexto extends StatelessWidget {
  const _BotaoCacaTexto({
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
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white24),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  texto,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
