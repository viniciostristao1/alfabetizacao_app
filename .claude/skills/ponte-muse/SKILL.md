---
name: ponte-muse
description: Registra (ou lê) a ponte com a Muse no Drive do projeto Primeiras Palavras / JOGO DO DAVI (/root/alfabetizacao_app) com o procedimento seguro do AGENTS.md §6 — baixa de novo, backup em /tmp, acrescenta só no fim, sobe e CONFERE o upload (sha256 + fim do arquivo). Usar OBRIGATORIAMENTE (a) ao começar/retomar qualquer sessão deste projeto (ler o fim da ponte e conferir com `git log`) e (b) no fim de cada bloco de trabalho — PLANO, EXECUTADO, PENDENCIA ou PERGUNTA — e depois de cada publicação de APK. Também quando o usuário disser "registra na ponte", "atualiza a Muse", "fecha o ciclo". Nunca dizer "registrado na ponte" sem ter visto UPLOAD CONFERIDO.
---

# Ponte com a Muse — Primeiras Palavras

Fonte da verdade: `AGENTS.md` §6. A ponte é a **única** fonte do que foi feito entre sessões
(a Muse lê o fim dela; o usuário cola a resposta no terminal). Esquecê-la = a próxima sessão
(e a Muse) não sabem o que foi feito. Em 2026-12-01 isso aconteceu: a ponte parou em T009
(28/11) enquanto saíam v0.106.6 → v0.106.13 — por isso esta skill e o `scripts/ponte.sh`.

## Ao começar/retomar a sessão (sempre)
1. `scripts/ponte.sh ler 60` — mostra o fim da ponte, o maior `Tnnn`, a próxima tarefa livre e o `git log`.
2. Conferir com o `git log`: se houver commits/versões **depois** do último EXECUTADO, a ponte está
   defasada → registrar o que falta (marcar "registro retroativo a partir do git log/APRENDIZADOS"
   e só afirmar o que dá para verificar; nunca inventar detalhe).
3. Ler o que a Muse/o usuário deixou como PERGUNTA/PENDENCIA aberta antes de agir.

## Ao registrar (PLANO / EXECUTADO / PENDENCIA / PERGUNTA)
1. Cabeçalho: `scripts/ponte.sh cabecalho EXECUTADO` (hora de Brasília + próximo Tnnn; mesmo Tnnn
   para PLANO e EXECUTADO da mesma tarefa: passe `T0nn` como 2º argumento).
2. Escrever a entrada num arquivo no scratchpad (não no repo), começando pelo cabeçalho. Modelo:
   ```
   ### [AAAA-MM-DD HH:MM] Tnnn · EXECUTADO (publicacao vX.Y.Z)   <- (publicacao ...) só se foi release

   <1-3 linhas: o que foi pedido e o que foi entregue>

   Checklist (hora de Brasilia):
   - [FEITO AAAA-MM-DD HH:MM] <passo> (commit abc1234, N testes, ...)
   - [PENDENTE] <o que depende do usuário>
   - [NAO FEITO: motivo] <o que não deu>
   Versao X.Y.Z+N, commits, testes, link do .apk (arquivo), nome, arquitetura.
   O que ainda falta: <...>
   ```
3. Regras da entrada: português **sem emoji** (o histórico é sem acento — prefira sem acento);
   **nunca** senha/chave/token/dado pessoal; `[FEITO]` só para o que foi conferido; no EXECUTADO de
   publicação, o link direto do `.apk`, versão+build e arquitetura.
4. `scripts/ponte.sh anexar <arquivo> --dry-run` → conferir o fim que seria gravado.
5. `scripts/ponte.sh anexar <arquivo>` → o script baixa de novo, guarda backup em
   `/tmp/ponte_backup_*.md`, confere ID/tamanho, acrescenta **só no fim**, sobe, baixa de novo e
   compara sha256. Só a linha **`UPLOAD CONFERIDO`** autoriza dizer "registrado na ponte".
6. Falhou (rclone, ID mudou, tamanho diferente)? Dizer **claramente no terminal** que o upload
   falhou, citar o backup, e seguir **sem fingir registro** (§6e). Não tente "consertar" o rclone nem
   trocar `client_id`/config — isso é outra decisão do usuário.

## Quando registrar (gatilhos — não esperar o usuário lembrar)
- **PLANO** — antes de implementar algo que o usuário aprovou/pediu (ou logo após, se foi pedido já em execução).
- **EXECUTADO** — fim de cada bloco (código + testes + commit), e de novo após publicar APK.
- **PENDENCIA/PERGUNTA** — sempre que ficar decisão com o usuário (ex.: aprovação de publicação, arte faltando).
- Mudança só de documentação grande também conta (1 EXECUTADO curto).

## Nunca
- Editar o arquivo no Drive "no braço" (só via `scripts/ponte.sh anexar`).
- Reescrever/apagar entradas antigas; só acrescentar no fim.
- Declarar "registrado" sem `UPLOAD CONFERIDO`.
