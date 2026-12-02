---
name: publicar-davi
description: Publica uma versão nova do app Primeiras Palavras / JOGO DO DAVI (/root/alfabetizacao_app) com todas as checagens — protocolo da VPS, analyze + suíte inteira, versão sincronizada (pubspec + versao.dart), ATUALIZACOES/APRENDIZADOS, commit, push, CI verde, release.sh, conferência do APK baixado e entrega do link direto do .apk com nome, versão e arquitetura, mais o registro na ponte com a Muse. Usar ao terminar uma mudança visível e o usuário pedir "publica", "gera o apk", "solta a versão", "manda o link", "pode executar" (da publicação). Não usar para mudança só de documentação (essa é só commit+push, sem versão, sem release) nem para republicar tag já existente sem ordem explícita (ver PROTOCOLO_VPS §3).
---

# Publicar — Primeiras Palavras

Fonte da verdade: `AGENTS.md` §4 e §5, `PROTOCOLO_VPS.md`, `scripts/release.sh`. Esta skill só
amarra a ordem e as armadilhas — se divergir do AGENTS, vale o AGENTS (e conserte a skill).

## 0. Portão
- Mudança **só de documentação/skills/scripts**? → `git add` + commit + push, **sem** versão, **sem**
  release (o CI só builda com mudança em `app/**`). Registrar na ponte (skill `ponte-muse`). Fim.
- Há mudança em `app/**`? Só publicar com **"pode executar"** (ou pedido explícito: "gera o apk",
  "publica", "manda o link"). A autorização vale **para aquela publicação**; a próxima pede de novo.
  Sem isso: commit **local** e parar.

## 1. Verificar (PROTOCOLO_VPS — não pular)
1. `free -h` (≈2 GB livres) e `ps aux | grep -Ei "dart|flutter|gradle"` (nada rodando).
2. **Um comando por vez**, `cd app`:
   `flutter analyze lib/ test/` → limpo; depois `flutter test --concurrency=1` (suíte **inteira**,
   não só o teste novo). Em segundo plano com log (`nohup … > /tmp/…log &`) quando a sessão for longa.
3. **Nunca** `flutter build apk` local — o APK só sai pelo CI.
4. Falhou por memória/OOM? Parar e relatar antes de tentar de novo.

## 2. Versão (sempre as duas, e o `+N` cresce)
- `app/pubspec.yaml` (`X.Y.Z+N`) e `app/lib/util/versao.dart` (`kVersao`). `versao_test` trava a igualdade.
- ⚠ **Patch que ganha dígito** (ex.: `0.106.9` → `0.106.10`) já estourou o título da Home em
  640×360 × fonte 1.3 (0,35 px). Está corrigido (`FittedBox`), mas **a suíte inteira é o que pega** isso.
- Docs: 1 linha em `ATUALIZACOES.md` (topo; linguagem para o usuário) e nota técnica em
  `APRENDIZADOS.md` (topo). Se mexeu em imagem/fundo: `IMAGENS.md` em dia.

## 3. Commit, push, CI
1. `git add -A && git commit` (mensagem `vX.Y.Z — resumo`; termine com a linha de atribuição do ambiente).
2. `git pull --rebase` se o remoto tiver commits novos (uploads de imagem do usuário entram assim); rodar de novo a verificação se mudou algo em `app/**`.
3. `git push`; achar o run do commit: `gh run list -L3 --json databaseId,headSha,status,displayTitle`.
4. `gh run watch <id> --exit-status` (se estourar o tempo da ferramenta, repita; **não** corte release
   com CI vermelho/em andamento).

## 4. Release e conferência
1. `scripts/release.sh vX.Y.Z "nota de 1 linha"` (não é idempotente; tag existente → PROTOCOLO_VPS §3, só com ordem).
2. Conferir: `gh release view vX.Y.Z --json assets,isPrerelease` → **2 assets**
   (`primeiras-palavras-X.Y.Z.apk` + `primeiras-palavras.apk`), `isPrerelease:false`.
3. Link fixo: `curl -sIL` → HTTP 200 e `content-type: application/vnd.android.package-archive`.
4. Baixar o `.apk` versionado (scratchpad) e abrir como zip (`python3 -I`): ABIs em `lib/`
   (esperado: arm64-v8a, armeabi-v7a, x86_64 = **universal**) e os assets novos presentes.

## 5. Ponte (obrigatório antes de dizer "concluído")
Skill `ponte-muse`: EXECUTADO com `(publicacao vX.Y.Z)`, commits, testes, versão, link, o que falta.
Só vale com **`UPLOAD CONFERIDO`**.

## 6. Entrega ao usuário (sempre esta forma)
Terminar com: link direto do `.apk` (**o arquivo**, não a página de releases) —
`https://github.com/viniciostristao1/alfabetizacao_app/releases/latest/download/primeiras-palavras.apk`
(+ o link fixo da versão) — **nome do arquivo, versão (+build) e arquitetura** (universal, com as ABIs
vistas no APK) e tamanho. Se não conseguir gerar o link, dizer isso **claramente** e explicar o motivo.

## Nunca
- Publicar sem a autorização do item 0; `flutter build apk` local; apagar/reescrever tag publicada sem ordem.
- Trocar `app/android/app/debug.keystore` (assinatura estável; trocar quebra o update por cima).
- Cortar release com CI não verde; declarar "ponte registrada" sem conferir o upload.
