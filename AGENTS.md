# AGENTS.md — Primeiras Palavras / Jogo do Davi

Entrada única do projeto: regras, estado atual e referência do app. O `CLAUDE.md` só aponta para cá.
O antigo `INICIO.md` foi fundido aqui em 2026-12-02; entradas antigas que citam `INICIO.md` falam deste arquivo.

App **Flutter** para uma **criança aprender a ler**: simples, tema escuro, offline e todo deitado (paisagem).
Mapa: §0 ordem de leitura · §1 regras de ouro · §2 código, armadilhas e lógica central · §3 verificação ·
§4 versão e publicação · §5 pronto · §6 canal externo (não se aplica) · **§7 estado atual** · **§8 o app**.

## 0. Ordem de leitura
1. **Este `AGENTS.md` inteiro** (§0–§8).
2. **Ao abrir a sessão:** `git pull`, `git log` e o §7. É a memória entre sessões.
3. **A skill do pedido** (tabela abaixo), antes de agir.
4. [`APRENDIZADOS.md`](APRENDIZADOS.md): só as ~5 entradas do topo. As antigas estão em [`docs/aprendizados/`](docs/aprendizados/).
5. [`IMPOSSIVEL.md`](IMPOSSIVEL.md): antes de propor ou começar algo novo, para não repetir o que já não deu.
6. [`ARQUITETURA.md`](ARQUITETURA.md): padrões (tela, palavra, subcategoria).
7. Pelo assunto:
   - [`NOVA_CATEGORIA.md`](NOVA_CATEGORIA.md) e [`NOVA_CONTA.md`](NOVA_CONTA.md): categoria nova (skill `nova-categoria`);
   - [`IMAGENS.md`](IMAGENS.md): toda tarefa com imagem ou fundo;
   - [`IDEIAS.md`](IDEIAS.md): o que vem (animações no topo).
8. [`PROTOCOLO_VPS.md`](PROTOCOLO_VPS.md): antes de rodar `analyze` ou `test`.
9. O código da feature que vai tocar (`app/lib/features/<feature>/`).

**Papéis dos docs:**
- `AGENTS.md`: regras, estado e referência.
- `ARQUITETURA`: padrões.
- `NOVA_CATEGORIA` e `NOVA_CONTA`: processos fechados.
- `IMAGENS`: imagens e fundos.
- `APRENDIZADOS`: diário técnico; topo = mais recente; antigas em `docs/aprendizados/`.
- `ATUALIZACOES`: o que mudou para o usuário; antigas em `docs/atualizacoes/`.
- `IDEIAS`: futuro.
- `IMPOSSIVEL`: o que se tentou e não deu.
- `PROTOCOLO_VPS`: como rodar na VPS.
- `scripts/guarda_docs.py`: confere os docs (§3).

**Skills** (`.claude/skills/`; skill fora desta tabela é skill esquecida):

| Skill | Por que existe | Quando usar | Como operar | Fonte da verdade |
|---|---|---|---|---|
| [`publicar-davi`](.claude/skills/publicar-davi/SKILL.md) | Publicar tem ordem fixa e trava de autorização | "pode executar" ou pedido de publicar mudança do app | conferências → versão → push → CI verde → `release.sh` → conferir o APK → link | §4 e `PROTOCOLO_VPS.md` |
| [`adicionar-imagem`](.claude/skills/adicionar-imagem/SKILL.md) | Integrar imagem tem passos mecânicos que erram fácil | o dono subiu uma imagem no repositório | identificar → `scripts/imagem_hd.py` (antes com `--dry-run`) → tabela do `IMAGENS.md` → teste | `IMAGENS.md` |
| [`fundos-do-app`](.claude/skills/fundos-do-app/SKILL.md) | Cada tela escolhe o fundo num lugar diferente | de onde vem um fundo; trocar fundo com imagem que já está no app | achar a tela na tabela → mudar a escolha → pubspec e teste | `IMAGENS.md` (tabela) |
| [`nova-categoria`](.claude/skills/nova-categoria/SKILL.md) | Categoria nova é um processo longo, já fechado em doc | "cria a categoria X" ou tipo de conta novo | pedir ao dono o que falta → seguir o processo → testes → commit local | `NOVA_CATEGORIA.md` e `NOVA_CONTA.md` |

## 1. Regras de ouro
- **Só esta pasta** (`/root/alfabetizacao_app/`): o trading mexe com dinheiro real, e os outros apps têm repositório e regras próprios.
- **Repositório público** (cota grátis de Actions): nada de segredo nem de dado pessoal da família (foto, voz, sobrenome, escola) em arquivo ou commit. Segredos de loja (`*.jks`, `key.properties`) já estão no `.gitignore`.
- **Assinatura estável:** o `app/android/app/debug.keystore` está no repositório de propósito. Apagar, trocar ou regenerar a chave faz o Android recusar a instalação por cima da versão do aparelho.
- **Sem build de APK na VPS:** ela é fraca e dividida com o robô do trading; o APK sai só pela CI. A verificação local segue o `PROTOCOLO_VPS.md` (§3).
- **Publicar só com o "pode executar" do dono**, a cada vez (§4).
- **As skills da tabela do §0** são o jeito de fazer as tarefas delas. Se uma skill divergir deste arquivo, vale este arquivo, e a skill é corrigida na hora.
- **Pode reorganizar o código** (decisão do dono, 2026-12-11):
  - vale juntar o que se repete, extrair widget comum, mover e renomear;
  - a prova é a suíte inteira verde antes e depois, mostrando que o comportamento não mudou;
  - primeiro uso (v0.107.0): as 4 telas de Temas (Objetos, Alimentos, Espaço, Nomes) viraram uma só, em `features/temas/`;
  - apagar teste, asset ou doc: dizer o motivo no commit e ao dono.
- **Público = criança:** poucos toques, texto grande, nada de fluxo confuso. Erro nunca trava nem frustra (no Modo Microfone: 3 tentativas e o app fala a palavra).
- **Sem canal externo** (§6): pergunta ao dono vai na conversa e, se ficar em aberto, no §7.

## 2. Código: convenções, armadilhas e lógica central
**Convenções** (conferidas no código em 2026-12-11):
- Texto de UI em português (pt-BR).
- **Cores:**
  - as do tema ficam em `AppColors` (`app/lib/theme/app_colors.dart`); as de categoria e nível, nos enums `Categoria` e `Nivel`;
  - cor nova vai para um desses lugares;
  - ainda há cor solta em 17 arquivos (37 só no `estudo_screen.dart`). É dívida, não molde. Os cards de Contas usam cor própria de propósito (ver [`NOVA_CONTA.md`](NOVA_CONTA.md) §3).
- **Estado:** `StatefulWidget` nas telas e serviços em `app/lib/services/` com `shared_preferences`. O Riverpod está montado (`ProviderScope` no `main.dart`), mas nenhuma tela o usa.
- **Feature-based:** telas em `features/<x>/`, modelos em `models/`, dados e lógica em `services/`.
- **Palavras:**
  - ficam em `services/banco_palavras.dart` como lista de sílabas, de 1 a 6;
  - o teste reprova sílaba vazia, quantidade fora disso e duplicata;
  - cada palavra nova exige uma frase em `services/banco_frases.dart`;
  - detalhes no `ARQUITETURA.md`.

**Armadilhas que valem hoje** (uma linha por erro que já custou caro; a versão é a da entrada no diário):
- **Animação sem fim** (o anel que pulsa nos Temas e no mapa): o `pumpAndSettle` não termina. Nos testes, `pump` com duração fixa (v0.16.0, v0.96.0).
- **O controle da animação nasce no `initState`:**
  - o `late final … = AnimationController(...)` preguiçoso nasce no `dispose` quando o anel não pulsa, e isso quebrou o fim dos testes (v0.96.0);
  - a tela comum de Temas (v0.107.0) segue a regra; só o mapa-múndi ainda usa o preguiçoso.
- **Animação que começa num toque:** no teste, `pump()` sem duração antes do `pump(duração)`, porque o 1º quadro só marca o início (v0.19.0; `test/mapa_mundi_test.dart`).
- **Animação que some sozinha** (o "+1"): o `pumpAndSettle` espera o fim, então a conferência vem antes, com `pump(100 ms)` (v0.10.0).
- **Prévia em PNG num teste:** aqui o `toByteData(format: png)` derruba o `flutter_tester`. Usar `rawRgba` + PNG em Dart + base64 na saída, uma captura por processo (v0.100.6; refeito e confirmado em 2026-12-12). No `flutter test`, as linhas saem com o prefixo `Shell: `: tirar antes de decodificar.
- **Área de toque maior que o anel** abre a fase vizinha. A caixa do anel tem só a altura dele (v0.12.0; `mapa_mundi_screen.dart`).
- **Foto nova nos Temas ou no mapa:** medir o aspecto de novo (`k…FotoAspect` em `models/`) e reposicionar os anéis (nos Temas, o `layout` do config da categoria), conferindo numa prévia (v0.7.0, v0.11.0).
- **O app é todo deitado** (`main.dart` trava paisagem): tela nova não volta para retrato ao sair (v0.3.1).

**Lógica central:**
- **Nível da palavra** = nº de sílabas: 1–2 Fácil, 3 Média, 4 Difícil. Com 5 ou 6, fica sem nível e só aparece por Temas e Selecionar.
- **Progresso da criança** (XP, moedas, fases, ordem, preferências):
  - fica no `shared_preferences`, com chaves de sufixo `_v1` (`xp_total_v1`, `moedas_v1`, `fases_*_concluidas_v1`…);
  - renomear uma chave apaga esse progresso no aparelho; chave nova pede migração.
- **Fundo do Estudo:** vem do menu da categoria (`fundoImagem`); sem ele, a tela cai no preto (`IMAGENS.md`).

## 3. Verificação local
Pelo [`PROTOCOLO_VPS.md`](PROTOCOLO_VPS.md): memória livre antes, um comando `flutter` por vez, nada de build.
```bash
free -h                                        # ~2 GB livres; nada de dart/flutter/gradle rodando
cd /root/alfabetizacao_app/app
/root/flutter/bin/flutter analyze lib/ test/   # tem de dar "No issues found!"
/root/flutter/bin/flutter test --concurrency=1 # suíte inteira verde
cd .. && python3 scripts/guarda_docs.py        # docs: tem de imprimir "ok"
```
- Em sessão longa, `analyze` e `test` rodam em segundo plano com log (`PROTOCOLO_VPS.md` §2).
- Rodar como root só emite um aviso.
- O guarda dos docs é leve e roda a qualquer hora. Mudança só de docs dispensa `analyze` e `test`.

## 4. Versão e publicação
1. **Versão:** toda mudança visível sobe o `app/pubspec.yaml` (`X.Y.Z+N`; o `+N` sempre cresce) e o `kVersao` em `app/lib/util/versao.dart`. O `versao_test` exige os dois iguais.
2. **Docs da versão:** uma linha no `ATUALIZACOES.md` (se visível) e uma nota no `APRENDIZADOS.md`; planos no `IDEIAS.md`.
3. **CI** (`.github/workflows/build-apk.yml`):
   - todo push no `main` que toca `app/**` (ou o próprio workflow) compila o APK universal na nuvem;
   - o APK vai para o release `ci-latest` (pré-release, asset `primeiras-palavras.apk`);
   - o link do dono só muda com o `release.sh`.
4. **Push:**
   - só docs, skills ou scripts: commit e push (não dispara a CI nem pede versão);
   - mudança em `app/**`: commit local; push e release só com o **"pode executar"** do dono, a cada vez, porque o push já compila e troca o APK do `ci-latest`.
5. **Commit:** `git add` com os caminhos do que mudou. Adicionar tudo de uma vez leva o que não devia (segredo, build, mudança de outra sessão), e o repositório é público.
6. **Publicar:**
   - pela skill `publicar-davi`: conferências, versão, push, CI verde, `scripts/release.sh vX.Y.Z "nota"` e conferência do APK baixado;
   - o `release.sh` não repete tag; republicar uma tag só com ordem (`PROTOCOLO_VPS.md` §3).
7. **Entrega** (pedido do dono, 2026-09-01): toda versão nova termina com o link direto do APK, que sempre aponta para o mais novo:
   `https://github.com/viniciostristao1/alfabetizacao_app/releases/latest/download/primeiras-palavras.apk`
8. **Play Store:** ainda não. Falta a chave de upload nos secrets; a CI assina com a chave de debug, que instala mas não serve para a loja. Ver `IDEIAS.md`.

## 5. Pronto (Definition of Done)
- [ ] Mexeu em `app/**`: `flutter analyze lib/ test/` limpo e a suíte inteira verde (§3).
- [ ] `python3 scripts/guarda_docs.py` imprime "ok".
- [ ] Texto de UI em pt-BR; cor nova no `AppColors` ou no enum; nada fora desta pasta.
- [ ] Banco de palavras: sílabas certas e frase para cada palavra nova (os testes conferem).
- [ ] Imagem ou fundo: seguiu o `IMAGENS.md` (original em `docs/imagens_originais/`, JPG 90 no pubspec, raiz limpa, teste do asset).
- [ ] Mudança visível: versão subida (`pubspec.yaml` + `versao.dart`), linha no `ATUALIZACOES.md` e nota no `APRENDIZADOS.md`.
- [ ] Erro que custou caro: a lição curta entra no §2 ("Armadilhas que valem hoje") no mesmo commit da correção.
- [ ] §7 atualizado (data, versão, nº de testes, publicado, pendências). Foi a falta disso que deixou o antigo INICIO.md parado numa versão velha.
- [ ] Commit por caminho; push conforme o §4.

## 6. Canal externo
Não se aplica. A ponte com a Muse foi desativada em 2026-12-08, por decisão do dono: ideias e decisões são conversadas direto com o Claude Code. O script e a skill da ponte saíram do repositório (estão no histórico do git). O arquivo antigo da ponte, até a entrada T012, ficou no Drive só como histórico.

## 7. Estado atual (atualizar a cada versão; item do §5)
**Atualizado em 2027-01-01 · versão `0.108.0+174`** (pubspec e `kVersao` iguais), **ainda não publicada**: espera o "pode executar" do dono.
- **Testes:** 313, em 43 arquivos `*_test.dart`, todos verdes em 2027-01-01 junto com `flutter analyze lib/ test/` limpo (o `temas_paisagem_test.dart` trouxe 14).
- **Publicado:** release `v0.107.0` (Latest, 2026-12-12), APK universal de 94,3 MiB (arm64-v8a, armeabi-v7a e x86_64), CI verde e APK baixado e aberto como zip. A anterior, `v0.106.19`, tinha os 4 fundos de tela em JPG 90.
- **Docs de 2026-12-11 (sem versão nova):** padronização pela Bíblia dos projetos:
  - diário e atualizações antigas em `docs/`;
  - armadilhas e lógica central no §2;
  - guarda `scripts/guarda_docs.py`;
  - skill `nova-categoria` e `IMPOSSIVEL.md`;
  - regra de reorganizar o código (§1).
- **v0.108.0 (2027-01-01, pedido do dono):**
  - Caça-Palavras refeito: arrasto corrigido (30% a 37% dos arrastos certos eram recusados), tabuleiro claro, toque na primeira e na última letra, dica com mãozinha;
  - cenas do dono nas Contas: mar na soma, deserto na subtração, floresta na multiplicação. **Falta a da divisão**;
  - botões vivos com bichos (`widgets/botao_vivo.dart`) e um menu só para 5 categorias (`features/menu_categoria/`);
  - **a confirmar com ele:** "animais nos botões" pode ter sido "animações" (mensagem ditada). Foram feitos os dois.
- **v0.107.0 (2026-12-12):** as 4 telas de Temas viraram uma (`features/temas/`), com a faísca no caminho e a festa no último tema. Objetos: o caminho agora liga anel a anel.
- **Próximo: animações** (pedido do dono em 2026-12-11). O dono escolheu a faísca, a festa e o **cenário vivo** (letra G da página de ideias).
  - Falta o cenário vivo nas 4 fotos dos Temas. Antes, prévias das outras 3 fotos para ele aprovar; depois, "pode executar".
  - Plano e decisões em aberto: `IDEIAS.md`, seção Animações.
- **Fundos HD por nível:** já estão Objetos, Alimentos, Espaço e Futebol (3 níveis cada) e os 5 habitats de Animais. Falta Nomes (3 níveis), à espera das imagens do dono. Tabela em `IMAGENS.md`.
- **Para o dono testar no aparelho:**
  - a v0.108.0: o arrasto do Caça-Palavras com o dedo da criança, a leitura da conta sobre as cenas e os bichos;
  - a v0.107.0: a faísca ao voltar de um tema terminado, a festa no último tema e o caminho dos Objetos (conferido só em quadros PNG, não no aparelho);
  - a v0.106.19: Home, Contas, Caça-Palavras e Coleções devem parecer iguais, agora em JPG;
  - a calibragem do Modo Microfone com a voz da criança (`IDEIAS.md`).

## 8. O app — referência
**Fluxo:**
- Home com **11 categorias** (`Categoria` em `models/categoria.dart`): Animais, Objetos, Alimentos, Nomes, Espaço, Contas, Escrever, Historinhas, Jogo da Velha, Futebol e Caça-Palavras. Emoji e cor são só apoio visual.
- Da Home vai para o menu da categoria (níveis, Temas ou modos) e dali para as telas de jogo e de leitura, com os botões embaixo.
- Níveis de palavras: Fácil (1–2 sílabas) · Média (3) · Difícil (4).
- Áudio: fala com `flutter_tts` e Modo Microfone com `speech_to_text`, de tolerância configurável.
- Gamificação: XP, moedas e nível em `services/progresso_repository.dart`.
- Meta futura: Play Store (§4).

**Princípios:**
1. Simples para a criança: poucos toques, texto grande, tema escuro.
2. Offline: tudo local, sem login nem nuvem.
3. Sem frustrar: erro nunca trava (3 tentativas e o app fala a palavra).
4. Dados curados: palavras e sílabas revisadas à mão em `banco_palavras.dart`.

**Técnico:**
- Flutter **3.44.7** em `/root/flutter`.
- Estado em `StatefulWidget` e serviços com `shared_preferences` (§2).
- Feature-based (`app/lib/features/<feature>/`).
- Pacote Android **`com.vinyapps.alfabetizacao`**. Nome no Android: **"Jogo do Davi"** (`AndroidManifest.xml`); título interno: "JOGO DO DAVI" (`home_screen.dart`).
- Palavra em caixa alta por padrão; a engrenagem troca o modo de leitura.
- Assinatura estável (§1). Ícone em `app/assets/icon/`.

**Estrutura do código (`app/lib/`; conferida com `ls` em 2026-12-11)** — como adicionar coisas: `ARQUITETURA.md`:
- `models/` — `categoria.dart` (enums `Categoria` e `Nivel`), `palavra.dart` (sílabas, `texto`,
  `nivelSilabas`, `sub`, `habitat`, `textoOverride`), `habitat.dart`, `regiao.dart`, `tema.dart` e os
  temas por categoria (`alimentos_tema`, `espaco_tema`, `nomes_tema`, `futebol_posicao`),
  `conta.dart`, `livro.dart`, `estudo_opcoes.dart` (`FundoTela`, `CorCaneta`), modos de jogo e de leitura.
- `services/` — `banco_palavras.dart` (lista curada + `palavrasDe`/`contarPalavras`/`palavrasDoHabitat`),
  `banco_frases.dart` (uma frase por palavra; ver ARQUITETURA), `banco_historinhas.dart`,
  `progresso_*.dart` (XP, moedas e fases), `config_*.dart` (preferências), voz, fala e reconhecimento,
  geradores (contas, grade do caça-palavras).
- `theme/` — `app_colors.dart` (cores do tema escuro), `app_theme.dart` (`buildAppTheme`).
- `util/` — `versao.dart` (`kVersao`).
- `features/` — `home/`, `estudo/` (palavra ou frase + fundo + caneta), uma pasta por categoria
  (`objetos`, `alimentos`, `nomes`, `espaco`, `futebol`, `contas`, `escrever`, `historinhas`,
  `jogo_da_velha`, `caca_palavras`, `habitat` = mapa de habitats dos Animais, `mapa_mundi`) e as de
  apoio (`selecao`, `colecao`, `config`, `menu_categoria` = o menu comum a Objetos, Alimentos, Nomes, Espaço e Futebol, `temas` = a tela de Temas comum às 4 categorias, com a
  faísca e a festa; cada categoria só passa os dados em `xxx_temas_screen.dart`).
- `main.dart` — trava paisagem e tela cheia (`immersiveSticky`) no app todo; o Estudo garante paisagem ao sair.

**Ambiente:** VPS com 1 vCPU e ~3,8 GB, dividida com o robô do trading. Dá para codar e rodar `analyze` e `test` (`PROTOCOLO_VPS.md`); o APK sai na nuvem (§4). O repositório é público por causa da cota de Actions do plano grátis.
