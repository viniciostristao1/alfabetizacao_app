---
name: adicionar-imagem
description: Integra uma imagem nova enviada pelo usuário no repo do Primeiras Palavras (/root/alfabetizacao_app) — detecta uploads soltos na raiz, identifica o conteúdo, comprime, move o original, registra no pubspec e liga ao nível/tela, com teste. Usar quando o usuário disser que colocou/subiu uma imagem no repositório ou pedir "usa essa imagem".
---

Ler antes: `IMAGENS.md` (convenções) e `AGENTS.md` (fluxo/versão).

1. `git fetch`; listar `.png/.jpg` soltos na raiz (local e `origin/main`). Para ver sem alterar nada, extrair com `git show origin/main:<arq>` para o scratchpad.
2. Abrir a imagem (preview reduzido) e dizer o QUE é: cena, fundo, figura. **Palavras não têm imagem** — a imagem liga a um nível/tela. Se não estiver claro, fazer UMA pergunta com sugestão; nunca inventar.
3. Comparar com os assets parecidos de `app/assets/` (pode ser versão HD de uma existente).
4. Perguntar ao usuário (só o que faltar): onde entra (categoria/nível/tela), se substitui ou é nova, se o card do menu também muda.
5. Gerar derivado: JPG q90, largura ≤ 1672 (PIL, LANCZOS) em `app/assets/<categoria>/`, nome `<categoria>_<nivel>[_hd].jpg`. Mostrar antes/depois de peso.
6. `git mv` do original para `docs/imagens_originais/` (fundo de nível: `fundos_hd_niveis/<categoria>_<nivel>_original.png`) + linha na tabela do README de lá (com o hash do upload). Raiz limpa. Capturas de verificação vão em `docs/screenshots/<versao>/`.
7. Registrar no `app/pubspec.yaml`; ligar no código (menu → `fundoImagem`, ou Temas).
8. Teste (molde `test/objetos_facil_hd_test.dart`), `flutter analyze lib/ test/` + `flutter test` (um por vez — VPS fraca), bump de versão (pubspec + `util/versao.dart`), ATUALIZACOES/APRENDIZADOS.
9. Commit local. **Push/release só com "pode executar"**; no fim, link direto do .apk + nome, versão, arquitetura.
