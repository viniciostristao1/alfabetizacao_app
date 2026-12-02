# CLAUDE.md — Primeiras Palavras / JOGO DO DAVI

Carregado automaticamente em toda sessão do Claude Code neste repo. Curto de propósito: as regras
vivem em `AGENTS.md` (não duplique aqui).

1. **Ler `INICIO.md` e `AGENTS.md` (§0 a §6) antes de agir** — inclusive a ponte com a Muse (§6).
2. **Ao abrir a sessão:** `scripts/ponte.sh ler` e conferir com `git log` (a ponte é a única memória entre sessões).
3. **Use as skills do projeto** (`.claude/skills/`): `publicar-davi`, `ponte-muse`,
   `adicionar-imagem`, `fundos-do-app`. Imagem nova no repo → `IMAGENS.md` + `scripts/imagem_hd.py`.
4. **Ao fim de cada bloco** (e de cada publicação): registrar na ponte com `ponte-muse` —
   só dizer "registrado" com `UPLOAD CONFERIDO`.
5. **Verificação local = `PROTOCOLO_VPS.md`** (`free -h`, um `flutter` por vez, `--concurrency=1`);
   APK **só** pelo CI. Publicar só com "pode executar" (ver `publicar-davi`).
