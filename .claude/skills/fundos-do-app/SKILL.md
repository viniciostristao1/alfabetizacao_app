---
name: fundos-do-app
description: Mapa dos fundos de tela do Primeiras Palavras. Mostra onde cada fundo é escolhido, quais existem por categoria e como trocar ou pôr fundo numa tela. Usar para saber de onde vem o fundo de uma tela ou para trocá-lo por uma imagem que já está no app. Não usar para integrar imagem nova que o dono subiu (adicionar-imagem) nem para publicar (publicar-davi).
---

Fonte da verdade: tabela "Como cada fundo é escolhido" em `IMAGENS.md` (manter atualizada ao mudar algo).

- **Estudo:** `fundoImagem` vem do menu da categoria (`features/<cat>/<cat>_menu_screen.dart`, `fundoDoNivel`; nas Contas, `features/contas/cena_conta.dart`); `estudo_screen.dart` desenha (`cover` + véu 0.12) só se o botão de fundo estiver em "Imagem". Continuações de fase repassam `widget.fundoImagem`.
- **Trocar fundo de um nível:** gerar JPG q90 (skill `adicionar-imagem`), apontar o `case` do nível, registrar no pubspec, atualizar `IMAGENS.md` e o teste.
- **Adicionar fundo a tela nova:** `Stack` com `Image.asset(cover, errorBuilder preto)` + véu; conferir contraste do texto.
- Antes de agir, perguntar só: qual tela/nível, e se o card do menu também muda (card é quase quadrado; imagem larga 2,2:1 é cortada nas laterais).
