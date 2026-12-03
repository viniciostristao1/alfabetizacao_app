# AGENTS.md — Primeiras Palavras / JOGO DO DAVI (porta de entrada: regras + estado + referência)

**Este é o ÚNICO arquivo de entrada do projeto** (o antigo `INICIO.md` foi fundido aqui em
2026-12-02 — entradas antigas da ponte e do histórico que citam `INICIO.md` falam deste arquivo).
O repositório é **self-contained**: tudo que você precisa está aqui. O `CLAUDE.md` da raiz só
aponta para cá.

App **Flutter** para uma **criança aprender a ler**: bem simples, tema **escuro**, offline.
Mapa deste arquivo: §0 ordem de leitura · §1 regras de ouro · §2 código · §3 verificação ·
§4 versão/release · §5 Definition of Done · §6 ponte com a Muse · **§7 estado atual** ·
**§8 o app (referência)**.

## 0. Ordem de leitura (sempre)
1. **Este `AGENTS.md` inteiro** (§0–§8) — regras, estado atual (§7) e o que é o app (§8).
2. **Ao abrir a sessão: `scripts/ponte.sh ler`** e conferir com `git log` (§6) — a ponte é a única
   memória entre sessões.
3. [`.claude/skills/`](.claude/skills/) — **ler a descrição das 4 skills antes de agir**
   (`publicar-davi`, `ponte-muse`, `adicionar-imagem`, `fundos-do-app`).
4. [`ARQUITETURA.md`](ARQUITETURA.md) — padrões (como adicionar tela/palavra/subcategoria).
5. [`NOVA_CATEGORIA.md`](NOVA_CATEGORIA.md) — **processo fechado p/ criar categoria
   completa de palavras** (Fácil/Médio/Difícil + Temas + Selecionar + Coleção). Ler INTEIRO
   antes de qualquer pedido de "cria a categoria X". Categoria de **Contas/matemática**
   → [`NOVA_CONTA.md`](NOVA_CONTA.md) (molde Multiplicação).
6. [`IMAGENS.md`](IMAGENS.md) — **toda tarefa que envolva imagem/fundo** (upload novo na raiz do
   repo, "troca o fundo de X", "coloquei uma imagem"). Convenções de pastas/nomes/pubspec/peso e
   tabela de cada fundo. Skills: **`adicionar-imagem`** (integrar upload: identificar, JPG 90
   ≤1672 px, `git mv` do original, pubspec, teste; usa `scripts/imagem_hd.py`) e **`fundos-do-app`**
   (onde cada fundo é definido e como trocar). Palavras NÃO têm imagem — a imagem é do nível/tela.
7. [`APRENDIZADOS.md`](APRENDIZADOS.md) — gotchas técnicos.
8. [`PROTOCOLO_VPS.md`](PROTOCOLO_VPS.md) — antes de rodar `analyze`/`test`: 1 comando
   por vez, fundo + log, sem build local (a VPS já derrubou sessão por OOM).
9. O código da feature que vai tocar (`app/lib/features/<feature>/`).

**Papéis dos docs:** `AGENTS.md` (regras + estado + referência) · `ARQUITETURA` (padrões) ·
`NOVA_CATEGORIA`/`NOVA_CONTA` (processos fechados) · `IMAGENS` (imagens/fundos) ·
`APRENDIZADOS` (técnico/gotchas, topo = mais recente) · `ATUALIZACOES` (changelog do usuário) ·
`IDEIAS` (futuro) · `PROTOCOLO_VPS` (como rodar na VPS).

## 1. Regras de ouro (NÃO violar)
- **Projeto isolado.** Só `/root/alfabetizacao_app/`. NUNCA tocar em `/root/trading*`,
  `/root/calistenia_app`, `/root/carlog_app`, `/root/lista_app`, `/root/adm-projetos`.
- **Não** compilar APK localmente (VPS fraca) — verifique com `analyze` + `test`. O build
  de release sai na **nuvem** quando houver CI.
- **Não** apagar/editar arquivos sem necessidade; derive/adicione.
- **Nunca commitar segredos** de assinatura (`*.jks`, `key.properties`) — já no `.gitignore`.
- **Skills do projeto (`.claude/skills/`) são o jeito PADRÃO de fazer estas tarefas — use-as, não
  refaça à mão:** `publicar-davi` (versão/CI/release/link), `ponte-muse` (ponte com a Muse, §6),
  `adicionar-imagem` + `fundos-do-app` (imagens/fundos). Se uma skill divergir deste arquivo, vale
  este arquivo — e a skill deve ser corrigida na mesma hora.
- **Registrar na ponte (§6) é obrigatório** ao começar a sessão (ler) e ao fim de cada bloco
  (PLANO/EXECUTADO/PENDENCIA/PERGUNTA) e de cada publicação — via `scripts/ponte.sh`. **Nunca**
  dizer "registrado" sem `UPLOAD CONFERIDO` na saída.
- **Verificação local segue o `PROTOCOLO_VPS.md`**: `free -h`, um comando `flutter` por vez,
  `flutter test --concurrency=1`.
- **Público = criança.** UI simples, texto grande, nada de fluxo confuso; erro **nunca**
  frustra (regra do futuro Modo Microfone: 3 tentativas + o app fala a palavra).

## 2. Convenções de código
- **Português (pt-BR)** em todo texto de UI.
- **Cores só via `AppColors`** (`theme/app_colors.dart`) — nunca `Color(0x...)` solto numa
  tela. (As cores de categoria/nível moram nos enums `Categoria`/`Nivel`.)
  Exceção documentada: os cards de Contas usam `const`s locais — ver
  [`NOVA_CONTA.md` §3](NOVA_CONTA.md) (nenhuma cor muda sem aprovação).
- **Estado = Riverpod** (já há `ProviderScope`); persistência local = **shared_preferences**
  (entra com a gamificação).
- **Arquitetura feature-based:** telas em `features/<x>/`, modelos em `models/`, dados/lógica
  em `services/`.
- **Palavras novas** vão em `services/banco_palavras.dart` como lista de **sílabas** (o nível
  = nº de sílabas). Ver ARQUITETURA. O teste garante 2–4 sílabas, sem vazio/duplicata.

## 3. Verificação local (obrigatória — as "conferências", ver `PROTOCOLO_VPS.md`)
```bash
free -h                                        # ~2 GB livres; nada de dart/flutter/gradle rodando
cd /root/alfabetizacao_app/app
/root/flutter/bin/flutter analyze lib/ test/   # tem de dar "No issues found!"
/root/flutter/bin/flutter test --concurrency=1 # tem de passar (suíte INTEIRA verde)
```
**Um comando `flutter` por vez** (nunca em paralelo); em sessão longa, em segundo plano com log.
Rodar como root só emite um aviso; funciona. **Não** rode `flutter build apk` (memória/tempo).

## 4. Fluxo de versão/release
1. Toda mudança visível: subir a versão em `app/pubspec.yaml` (`X.Y.Z+N`, o `+N`/versionCode
   **cresce**) e o `kVersao` em `app/lib/util/versao.dart`.
2. 1 linha em [`ATUALIZACOES.md`](ATUALIZACOES.md) (se visível) + nota técnica em
   [`APRENDIZADOS.md`](APRENDIZADOS.md). Planos → [`IDEIAS.md`](IDEIAS.md).
3. **CI montado** (`.github/workflows/build-apk.yml`): todo push no `main` que toca `app/**`
   compila o APK release universal **na nuvem** (a VPS é fraca — NUNCA `flutter build apk` local)
   e publica no release rolling `ci-latest` (asset de nome fixo `primeiras-palavras.apk`).
4. **Use a skill `publicar-davi`** (ela segue este §4 + `PROTOCOLO_VPS.md` e confere o APK baixado).
   **⭐ REGRA DO USUÁRIO (2026-09-01): SEMPRE que concluir uma versão nova, ENTREGAR a ele o
   link direto do APK.** Passos (o `gh` já está autenticado como `viniciostristao1`):
   ```bash
   git add -A && git commit -m "vX.Y.Z — <resumo>"
   git push                                    # dispara o CI
   # espera o CI ficar VERDE (publica em ci-latest) antes de cortar o release:
   gh run watch "$(gh run list -L1 --json databaseId -q '.[0].databaseId')" --exit-status
   scripts/release.sh vX.Y.Z "<nota de 1 linha>"   # cria o release nomeado a partir do ci-latest
   ```
   **Link perene pra mandar (aponta SEMPRE pro APK mais novo, sem trocar de URL):**
   `https://github.com/viniciostristao1/alfabetizacao_app/releases/latest/download/primeiras-palavras.apk`
5. **Play Store:** ainda não — falta a keystore de upload via secrets (o CI hoje assina com a
   chave de DEBUG, que instala mas não serve pra loja). Ver IDEIAS.

## 5. Definition of Done (checklist)
- [ ] `flutter analyze lib/ test/` limpo e `flutter test` verde.
- [ ] Texto de UI em pt-BR; cores via `AppColors`/enums; nada fora de `/root/alfabetizacao_app/`.
- [ ] Se mexeu no banco de palavras: sílabas corretas (2–4), sem duplicata; teste passa.
- [ ] Entrada na ponte (`ponte-muse`) com **UPLOAD CONFERIDO** (início da sessão: ler; fim do bloco: EXECUTADO).
- [ ] Se mexeu em imagem/fundo: seguiu `IMAGENS.md` (original em `docs/imagens_originais/`, derivado JPG 90 no pubspec, raiz do repo limpa, teste do asset).
- [ ] Versão subida (`pubspec.yaml` + `versao.dart`) se a mudança é visível.
- [ ] 1 linha em `ATUALIZACOES.md` (se visível) + nota em `APRENDIZADOS.md`.
- [ ] **§7 "Estado atual" deste arquivo atualizado** (versão, nº de testes, pendências, data) — foi o que deixou o antigo INICIO.md em v0.102.0 quando o app já ia em v0.106.

## 6. Ponte com a Muse (Drive)

Canal entre a IA-VPS (aqui) e a Muse (chat do Claude, que responde ao Vinicios).
(a) O que e: arquivo `gdrive:Muse/ponte_jogo_do_davi/ponte_jogo_do_davi.md`
(id `1BpXcDxJiXjukT8tfhKq-bgAnvlko_mdk`). A IA-VPS escreve; a Muse le o fim
e responde no chat; o Vinicios cola a resposta no terminal.
(b) Procedimento seguro de escrita com rclone (sempre, uma etapa por vez):
baixar de novo antes de editar; guardar copia de seguranca com data e hora em
`/tmp`; conferir tamanho e ModTime; acrescentar SO no fim; subir; baixar de
novo e conferir que o fim e o que voce escreveu.
(c) Regra: TODA entrada (PLANO, EXECUTADO, PENDENCIA) sobe para o Drive no
mesmo momento em que aparece no terminal. Nunca dizer "registrado na ponte"
sem ter conferido o upload (tamanho novo + fim do arquivo baixado de novo).
(d) Formato: cabecalho `### [AAAA-MM-DD HH:MM] Tnnn · PLANO/EXECUTADO/PENDENCIA`
(UTF-8, sem emoji, hora de Brasilia via `TZ=America/Sao_Paulo date +"%Y-%m-%d %H:%M"`);
no EXECUTADO, checklist com `[FEITO AAAA-MM-DD HH:MM]`, `[PENDENTE]` ou
`[NAO FEITO: motivo]`, alem de commits, testes, versao, link do .apk e
"O que ainda falta". Nunca gravar senhas, chaves ou dados pessoais.
(e) Se o rclone falhar: dizer claramente no terminal que o upload falhou e
seguir (sem fingir registro).
(f) A ponte e a UNICA fonte do que foi feito entre sessoes: ao retomar, ler o
fim dela e conferir com `git log`.
(g) **Ferramenta:** `scripts/ponte.sh ler|cabecalho|anexar` (skill `ponte-muse`) faz os passos
(b) e a conferencia (c) automaticamente (baixa de novo, backup em /tmp, so no fim, sha256).
Nao editar o arquivo do Drive de outro jeito.

## 7. Estado atual (atualizar a cada versão — item do §5)

**Atualizado em 2026-12-02 · versão `0.106.17+170`** (pubspec + `kVersao` iguais) · `flutter analyze
lib/ test/` limpo · **268 testes** (37 arquivos em `app/test/`).
- **Publicado:** release `v0.106.17` (APK universal, link perene no §4). Último commit de
  tooling/docs sem versão nova: ferramentas (`scripts/ponte.sh`, `scripts/imagem_hd.py`), skills e
  teste genérico dos fundos HD.
- **Fundos HD por nível (JPG 90, 1672 px, `*_hd.jpg`) já integrados:** Objetos (Fácil/Médio/Difícil),
  Alimentos (3), Espaço (3), Futebol (3), Animais › Ártico, Savana, Selva e Aquático. **Faltam:** Nomes (3 níveis) e Animais Aves/Fazenda
  (aguardam imagens do usuário). Tabela completa e pendências → `IMAGENS.md`.
- **Decisão em aberto (pergunta ao usuário desde a ponte T009):** converter `caca_fundo.png`,
  `contas_fundo`, `home_fundo`, `colecao_fundo` (PNG de 2–3 MB) para JPG 90 (~−8 MB no APK).
- **Ponte com a Muse:** última entrada T012 (próxima livre T013) — confirme com `scripts/ponte.sh ler`.
- **Para o usuário testar:** APK v0.106.17 no aparelho (ajuste de moedas ao tocar no selo; HD de Objetos, Alimentos, Espaço, Futebol, Animais Ártico/Savana/Selva/Aquático; Home com cards semitransparentes).

## 8. O app — referência

**Fluxo:** Home com **11 categorias** (`Categoria` em `models/categoria.dart`: Animais, Objetos,
Alimentos, Nomes, Espaço, Contas, Escrever, Historinhas, Jogo da Velha, Futebol, Caça-Palavras;
emoji/cor são só apoio visual) → nível/modo conforme a categoria → telas de jogo em **paisagem**
e de leitura, botões embaixo. Níveis de palavras: Fácil (1–2 sílabas) · Média (3) · Difícil (4).
Com áudio (TTS `flutter_tts` + Modo Microfone `speech_to_text`, tolerância configurável) e
gamificação (moedas/XP/nível via `services/progresso_repository.dart` + `shared_preferences`).
Meta futura: Play Store (ver §4.5 e `IDEIAS.md`).

**Princípios (não violar):** (1) **simples pra criança** — poucos toques, texto grande, tema escuro;
(2) **offline** — 100% local, sem login/nuvem; (3) **sem frustrar** — erro nunca trava (3 tentativas +
o app fala a palavra); (4) **dados curados** — palavras/sílabas revisadas à mão em `banco_palavras.dart`.

**Técnico:** Flutter **3.44.7** em `/root/flutter` · estado **Riverpod** + **shared_preferences** ·
arquitetura **feature-based** (`app/lib/features/<feature>/`) · pacote Android
**`com.vinyapps.alfabetizacao`**, nome de exibição **"Primeiras Palavras"** (app do usuário: "JOGO DO DAVI") ·
palavra em **CAIXA ALTA** · assinatura estável (`app/android/app/debug.keystore` versionado —
**NÃO apagar/trocar**: trocar quebra o update por cima) · ícone em `app/assets/icon/`.

**Estrutura do código (`app/lib/`)** — padrões de "como adicionar" → `ARQUITETURA.md`:
- `models/` — `categoria.dart` (enums `Categoria` e `Nivel`), `palavra.dart` (sílabas, `texto`,
  `nivelSilabas`, `sub`, `habitat`, `textoOverride`), `habitat.dart`, `regiao.dart`, `tema.dart` e os
  temas por categoria (`alimentos_tema`, `espaco_tema`, `nomes_tema`, `futebol_posicao`),
  `conta.dart`, `livro.dart`, `estudo_opcoes.dart` (`FundoTela`, `CorCaneta`), modos de jogo/leitura.
- `services/` — `banco_palavras.dart` (lista curada + `palavrasDe`/`contarPalavras`/`palavrasDoHabitat`),
  `banco_frases.dart` (frases; cada palavra nova exige uma — ver ARQUITETURA), `banco_historinhas.dart`,
  `progresso_*.dart` (moedas/XP/fases), `config_*.dart` (preferências), voz/fala/reconhecimento,
  geradores (contas, grade do caça-palavras).
- `theme/` — `app_colors.dart` (tokens do tema escuro), `app_theme.dart` (`buildAppTheme`).
- `util/` — `versao.dart` (`kVersao`).
- `features/` — `home/`, `estudo/` (paisagem: palavra/frase + fundo + caneta), uma pasta por categoria
  (`objetos`, `alimentos`, `nomes`, `espaco`, `futebol`, `contas`, `escrever`, `historinhas`,
  `jogo_da_velha`, `caca_palavras`, `habitat` = mapa de habitats dos Animais, `mapa_mundi`) e de
  apoio (`selecao`, `colecao`, `config`).
- `main.dart` — trava retrato global; telas de jogo giram p/ paisagem e restauram ao sair.

**Ambiente:** VPS ~1 vCPU e pouca RAM (3,8 GB) — OK para codar/`analyze`/`test` (ver
`PROTOCOLO_VPS.md`); **o APK sai na nuvem** via CI (`.github/workflows/build-apk.yml` → `ci-latest`).
O repo é **público** por causa da cota de Actions no plano grátis.
