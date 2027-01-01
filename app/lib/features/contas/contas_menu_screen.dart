import 'package:flutter/material.dart';

import '../../models/conta.dart';
import '../../services/gerador_contas.dart';
import '../../widgets/botao_vivo.dart';
import 'conta_estudo_screen.dart';
import 'escrever_contas_screen.dart';

/// Menu do tema **Contas** (PAISAGEM, tela cheia): soma/subtração/mistas × 1 ou 2
/// dígitos, **multiplicação 2 à 7 (fácil) e 8 a 15 (médio)**, **divisão até 20
/// (fácil) e até 100 (difícil)**, **até 20**, ou **escrever contas**. Grade 4
/// colunas com rolagem (12 cards: rola no celular deitado; no tablet rola pouco).
class ContasMenuScreen extends StatelessWidget {
  const ContasMenuScreen({super.key});

  static const _verde = Color(0xFF4CAF50);
  static const _laranja = Color(0xFFF44336);
  static const _azul = Color(0xFF2196F3);
  static const _teal = Color(0xFF9C27B0);
  static const _rosa = Color(0xFFFF9800);
  static const _multi = Color(0xFF009688);
  static const _medio = Color(0xFFE91E63);
  static const _divF = Color(0xFF795548);
  static const _divD = Color(0xFF3F51B5);

  void _estudo(BuildContext context, String titulo, List<Conta> contas) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ContaEstudoScreen(titulo: titulo, contas: contas),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Cada item: (bicho, rótulo, sub, cor, ação). O bicho mora na cena da
    // operação: mar na soma, deserto na subtração, floresta na multiplicação.
    final itens = <(String, String, String, Color, VoidCallback)>[
      ('🐠', '+ Soma', '1 dígito', _verde, () => _estudo(context, '🧮  Soma · 1 dígito',
          gerarContas(operacao: OperacaoConta.soma, digitos: 1))),
      ('🐙', '+ Soma', '2 dígitos', _verde, () => _estudo(context, '🧮  Soma · 2 dígitos',
          gerarContas(operacao: OperacaoConta.soma, digitos: 2))),
      ('🦎', '− Subtração', '1 dígito', _laranja, () => _estudo(
          context, '🧮  Subtração · 1 dígito',
          gerarContas(operacao: OperacaoConta.subtracao, digitos: 1))),
      ('🐫', '− Subtração', '2 dígitos', _laranja, () => _estudo(
          context, '🧮  Subtração · 2 dígitos',
          gerarContas(operacao: OperacaoConta.subtracao, digitos: 2))),
      ('🐶', '+− Mistas', '1 dígito', _azul, () => _estudo(context, '🧮  Mistas · 1 dígito',
          gerarContas(operacao: OperacaoConta.mistas, digitos: 1))),
      ('🐺', '+− Mistas', '2 dígitos', _azul, () => _estudo(context, '🧮  Mistas · 2 dígitos',
          gerarContas(operacao: OperacaoConta.mistas, digitos: 2))),
      ('🐰', '× 2 à 7', 'fácil', _multi, () => _estudo(
          context, '🧮  2 à 7 • fácil', gerarMultiplicacaoFacil())),
      ('🦊', '× 8 a 15', 'Médio', _medio, () => _estudo(
          context, '🧮  8 a 15 • Médio', gerarMultiplicacaoMedio())),
      ('🐧', '÷ até 20', 'fácil', _divF, () => _estudo(
          context, '🧮  ÷ até 20 • fácil', gerarDivisaoFacil())),
      ('🐻', '÷ até 100', 'difícil', _divD, () => _estudo(
          context, '🧮  ÷ até 100 • difícil', gerarDivisaoDificil())),
      ('🐬', '🔟 Até 20', 'soma até 20', _teal,
          () => _estudo(context, '🧮  Até 20', gerarContasAte(20))),
      ('🦉', '✏️ Escrever', 'as suas contas', _rosa, () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const EscreverContasScreen()))),
    ];

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/contas/contas_fundo.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const ColoredBox(color: Colors.black),
            ),
          ),
          Positioned.fill(
            child: Container(color: Colors.black.withValues(alpha: 0.22)),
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
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 80, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 4,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 2.3,
                      children: [
                        for (final (i, (bicho, rotulo, sub, cor, onTap))
                            in itens.indexed)
                          BotaoVivo(
                            ordem: i,
                            bicho: bicho,
                            raio: 16,
                            fracaoBicho: 0.5,
                            child: _ContaCard(
                                titulo: rotulo,
                                sub: sub,
                                cor: cor,
                                onTap: onTap),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContaCard extends StatelessWidget {
  const _ContaCard({
    required this.titulo,
    required this.sub,
    required this.cor,
    required this.onTap,
  });

  final String titulo;
  final String sub;
  final Color cor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: cor,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: _TituloComSimbolo(titulo: titulo),
              ),
              const SizedBox(height: 1),
              Text(
                sub,
                style: const TextStyle(fontSize: 14, color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "+ Soma": o sinal maior que a palavra. Título sem sinal (Até 20, Escrever)
/// sai num tamanho só.
class _TituloComSimbolo extends StatelessWidget {
  const _TituloComSimbolo({required this.titulo});
  final String titulo;

  static TextStyle _estilo(double tamanho) => TextStyle(
      fontSize: tamanho, fontWeight: FontWeight.w900, color: Colors.white);

  @override
  Widget build(BuildContext context) {
    final sinal = RegExp(r'^(\+−|[+−×÷]) ').stringMatch(titulo);
    if (sinal == null) {
      return Text(titulo, textAlign: TextAlign.center, style: _estilo(17));
    }
    return Text.rich(
      TextSpan(children: [
        TextSpan(text: sinal, style: _estilo(24)),
        TextSpan(text: titulo.substring(sinal.length), style: _estilo(19)),
      ]),
      textAlign: TextAlign.center,
    );
  }
}
