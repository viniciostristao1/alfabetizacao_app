import '../../models/conta.dart';

/// Cena de fundo da conta (arte do dono, 2027-01-01): cada operação tem a sua,
/// inclusive dentro das Mistas e das contas escritas. A divisão ainda não tem
/// arte: devolve null e a tela fica no fundo preto.
String? cenaDaConta(Conta c) {
  if (c.divisao) return null;
  if (c.vezes) return 'assets/contas/contas_multiplicacao_hd.jpg'; // floresta
  return c.soma
      ? 'assets/contas/contas_soma_hd.jpg' // fundo do mar
      : 'assets/contas/contas_subtracao_hd.jpg'; // deserto
}
