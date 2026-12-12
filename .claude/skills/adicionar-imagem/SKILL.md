---
name: adicionar-imagem
description: Integra no Primeiras Palavras uma imagem que o dono subiu no repositório. Identifica o conteúdo, gera o JPG 90, move o original, registra no pubspec e liga ao nível ou à tela, com teste. Usar quando o dono disser que subiu uma imagem ou pedir para usar uma imagem nova. Não usar para só descobrir onde um fundo é escolhido (fundos-do-app) nem para publicar (publicar-davi).
---

Ler antes: `IMAGENS.md` (convenções) e `AGENTS.md` (fluxo/versão).

1. `git fetch`; listar `.png/.jpg` soltos na raiz (local e `origin/main`). Para ver sem alterar nada, extrair com `git show origin/main:<arq>` para o scratchpad.
2. Abrir a imagem (preview reduzido) e dizer o QUE é: cena, fundo, figura. **Palavras não têm imagem** — a imagem liga a um nível/tela. Se não estiver claro, fazer UMA pergunta com sugestão; nunca inventar.
3. Comparar com os assets parecidos de `app/assets/` (pode ser versão HD de uma existente).
4. Perguntar ao usuário (só o que faltar): onde entra (categoria/nível/tela), se substitui ou é nova, se o card do menu também muda.
5. **Rodar o script** (faz os passos mecânicos sempre iguais — não refaça à mão):
   `python3 scripts/imagem_hd.py <upload.png> <categoria> <nivel> --dry-run` (confere), depois sem `--dry-run`.
   Ele: `git mv` do original → `docs/imagens_originais/fundos_hd_niveis/<cat>_<nivel>_original.png`;
   JPG q90, 1672 px → `app/assets/<cat>/<cat>_<nivel>_hd.jpg`; linha no `pubspec.yaml`; linha na
   tabela de `docs/imagens_originais/README.md` (com o hash do upload); troca o `Nivel.X => '…png'` no
   `*_menu_screen.dart` (se não achar um lugar só, avisa "MANUAL"). Lê o que ele imprime: avisos (⚠) são tarefa sua.
6. Fora do escopo do script (você faz): linha da categoria na tabela de `IMAGENS.md` + tirar da lista
   de Pendências; imagem que NÃO é fundo de nível (Temas, Home, Contas…) segue `IMAGENS.md` à mão.
7. Capturas de verificação (se fizer) em `docs/screenshots/<versao>/`.
8. Testes: o de asset é **genérico** (`test/fundos_hd_assets_test.dart` pega qualquer `*_hd.jpg`: pubspec, ≤1 MB, ≤1672 px, usado no código); acrescente só o teste de widget do nível (molde `test/espaco_hd_test.dart`). `flutter analyze lib/ test/` + `flutter test --concurrency=1` (um por vez — PROTOCOLO_VPS), bump de versão (pubspec + `util/versao.dart`), ATUALIZACOES/APRENDIZADOS.
9. Atualizar o §7 do `AGENTS.md`; `python3 scripts/guarda_docs.py` tem de imprimir "ok". Commit local, por caminho. **Push e release só com "pode executar"** (AGENTS §4) → skill `publicar-davi` (entrega o link direto do .apk + nome, versão, arquitetura).
