#!/usr/bin/env bash
# ponte.sh — escreve/lê a ponte com a Muse (AGENTS.md §6) com o procedimento seguro.
#
# Uso:
#   scripts/ponte.sh ler [N]                     últimas N linhas (60) + último cabeçalho + próximo Tnnn
#   scripts/ponte.sh cabecalho TIPO [Tnnn]       imprime o cabeçalho com hora de Brasília
#                                                TIPO = PLANO | EXECUTADO | PERGUNTA | PENDENCIA
#   scripts/ponte.sh anexar ARQUIVO [--dry-run]  acrescenta ARQUIVO no FIM da ponte e CONFERE o upload
#
# ARQUIVO = a entrada completa, 1ª linha = cabeçalho `### [AAAA-MM-DD HH:MM] Tnnn · TIPO`.
# O que o `anexar` faz (os 6 passos do §6, sempre nesta ordem; qualquer falha PARA e diz isso):
#   1. baixa a ponte de novo (nunca edita cópia velha);
#   2. guarda cópia de segurança com data/hora em /tmp/ponte_backup_*.md;
#   3. confere ID do arquivo, tamanho e ModTime no Drive;
#   4. valida a entrada (cabeçalho, sem emoji, sem segredo, 1 cabeçalho só);
#   5. acrescenta SÓ no fim e sobe;
#   6. baixa de novo e confere (sha256 + fim do arquivo). Só então imprime "UPLOAD CONFERIDO".
# NUNCA dizer "registrado na ponte" sem ter visto "UPLOAD CONFERIDO" na saída.
set -euo pipefail

REMOTE_DIR="gdrive:Muse/ponte_jogo_do_davi"
NOME="ponte_jogo_do_davi.md"
ID_ESPERADO="1BpXcDxJiXjukT8tfhKq-bgAnvlko_mdk"
TIPOS="PLANO|EXECUTADO|PERGUNTA|PENDENCIA"
HDR_RE="^### \[[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}\] T[0-9]{3} · ($TIPOS)"

die() { echo "ERRO: $*" >&2; exit 1; }
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
rcerr="$tmp/rclone.err"

rc() { rclone "$@" 2>>"$rcerr" || { echo "ERRO: rclone $1 falhou — o upload NÃO foi feito/conferido:" >&2; tail -5 "$rcerr" >&2; exit 2; }; }

baixar() { rc copyto "$REMOTE_DIR/$NOME" "$1"; [ -s "$1" ] || die "download vazio"; }

info_remoto() {  # imprime "ID TAMANHO MODTIME"
  rc lsjson "$REMOTE_DIR/" --files-only > "$tmp/ls.json"
  python3 -I - "$NOME" "$tmp/ls.json" <<'PY'
import json,sys
nome,p=sys.argv[1],sys.argv[2]
for x in json.load(open(p)):
    if x["Name"]==nome:
        print(x["ID"],x["Size"],x["ModTime"]); break
else:
    sys.exit(1)
PY
}

proximo_t() {  # lê o maior Tnnn de um arquivo da ponte
  grep -Eo '^### \[[^]]*\] T[0-9]{3}' "$1" | grep -Eo 'T[0-9]{3}' | sort | tail -1
}

cmd="${1:-}"; shift || true
case "$cmd" in
  ler)
    N="${1:-60}"
    baixar "$tmp/ponte.md"
    echo "→ $(wc -c < "$tmp/ponte.md") bytes; $(grep -c '^### \[' "$tmp/ponte.md") entradas"
    ult="$(proximo_t "$tmp/ponte.md")"
    echo "→ último cabeçalho: $(grep -E '^### \[' "$tmp/ponte.md" | tail -1)"
    echo "→ maior tarefa: $ult  (próxima livre: T$(printf '%03d' $((10#${ult#T}+1))))"
    echo "→ git log (confira com ele ao retomar, §6f):"; git -C "$(dirname "$0")/.." log --oneline -5 | sed 's/^/    /'
    echo "─── últimas $N linhas ───"; tail -n "$N" "$tmp/ponte.md"
    ;;
  cabecalho)
    tipo="${1:?uso: cabecalho TIPO [Tnnn]}"; t="${2:-}"
    echo "$tipo" | grep -Eq "^($TIPOS)$" || die "TIPO deve ser $TIPOS"
    if [ -z "$t" ]; then baixar "$tmp/ponte.md"; ult="$(proximo_t "$tmp/ponte.md")"; t="T$(printf '%03d' $((10#${ult#T}+1)))"; fi
    echo "### [$(TZ=America/Sao_Paulo date +'%Y-%m-%d %H:%M')] $t · $tipo"
    ;;
  anexar)
    ent="${1:?uso: anexar ARQUIVO [--dry-run]}"; dry="${2:-}"
    [ -s "$ent" ] || die "arquivo de entrada vazio/inexistente: $ent"
    # 4. valida a entrada (antes de tocar em qualquer coisa)
    head -1 "$ent" | grep -Eq "$HDR_RE" || die "1ª linha não é cabeçalho válido: ### [AAAA-MM-DD HH:MM] Tnnn · $TIPOS"
    [ "$(grep -c '^### \[' "$ent")" = 1 ] || die "a entrada deve ter UM cabeçalho só"
    python3 -I - "$ent" <<'PY' || die "entrada reprovada na validação (acima)"
import re,sys
t=open(sys.argv[1],encoding="utf-8").read()   # UTF-8 obrigatório
bad=[c for c in t if ord(c)>=0x2190 or c in "️‍"]
if bad: print("emoji/símbolo proibido:",set(bad)); sys.exit(1)
pad=r"(oc_sk_|ghp_|gho_|github_pat_|ya29\.|AIza|-----BEGIN|(senha|password|token|api[_-]?key|secret)\s*[:=])"
m=re.search(pad,t,re.I)
if m: print("possível segredo:",m.group(0)); sys.exit(1)
PY
    # 1-3. baixa de novo, backup, confere no Drive
    baixar "$tmp/antes.md"
    read -r id tam mod < <(info_remoto) || die "ponte não encontrada no Drive"
    [ "$id" = "$ID_ESPERADO" ] || die "ID do arquivo mudou ($id != $ID_ESPERADO) — pare e avise o usuário"
    [ "$tam" = "$(wc -c < "$tmp/antes.md")" ] || die "tamanho no Drive ($tam) != baixado — alguém escreveu; rode de novo"
    bk="/tmp/ponte_backup_$(TZ=America/Sao_Paulo date +%Y%m%d_%H%M%S).md"; cp "$tmp/antes.md" "$bk"
    echo "→ backup: $bk | Drive: id=$id tamanho=$tam modtime=$mod"
    # 5. SÓ no fim
    cp "$tmp/antes.md" "$tmp/depois.md"
    [ -n "$(tail -c1 "$tmp/depois.md")" ] && echo >> "$tmp/depois.md"
    printf -- '---\n\n' >> "$tmp/depois.md"; cat "$ent" >> "$tmp/depois.md"
    [ -n "$(tail -c1 "$tmp/depois.md")" ] && echo >> "$tmp/depois.md"
    cmp -n "$tam" "$tmp/antes.md" "$tmp/depois.md" || die "o começo do arquivo mudou — abortado (nada foi enviado)"
    novo="$(wc -c < "$tmp/depois.md")"
    if [ "$dry" = "--dry-run" ]; then
      echo "→ DRY-RUN: nada enviado. $tam -> $novo bytes. Fim que seria gravado:"; tail -n 8 "$tmp/depois.md"; exit 0
    fi
    # sobe (mesmo caminho = mesmo arquivo/ID) e 6. confere
    rc copyto "$tmp/depois.md" "$REMOTE_DIR/$NOME"
    baixar "$tmp/conf.md"
    read -r id2 tam2 _ < <(info_remoto) || die "não consegui reler o Drive"
    [ "$id2" = "$ID_ESPERADO" ] || die "ID mudou após o upload ($id2) — AVISE o usuário; backup em $bk"
    [ "$(sha256sum < "$tmp/conf.md")" = "$(sha256sum < "$tmp/depois.md")" ] || die "conteúdo baixado difere do enviado — NÃO registrado; backup em $bk"
    [ "$tam2" = "$novo" ] || die "tamanho no Drive ($tam2) != esperado ($novo); backup em $bk"
    cmp -s <(tail -n 3 "$ent") <(tail -n 3 "$tmp/conf.md") || die "o fim do arquivo baixado não é o que foi escrito; backup em $bk"
    echo "UPLOAD CONFERIDO: $tam -> $tam2 bytes; sha256 igual; fim = $(head -1 "$ent")"
    ;;
  *) sed -n '2,22p' "$0" | sed 's/^# \{0,1\}//'; exit 64 ;;
esac
