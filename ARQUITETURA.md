# ARQUITETURA.md — padrões de Primeiras Palavras (como fazer as coisas)

Mapa dos padrões recorrentes. Leia junto com [`AGENTS.md`](AGENTS.md).

## Fluxo de telas
```
HomeScreen (retrato)         → escolhe Categoria
    └─ XxxMenuScreen (paisagem) → Fácil/Médio/Difícil em cima, Temas embaixo
         ├─ EstudoScreen (PAISAGEM) → uma palavra por vez + botões
         └─ XxxTemasScreen (paisagem) → foto + 4 anéis de fase + botões
              (fina: passa os dados à `TemasPaisagemScreen`, a tela comum em `features/temas/`)
              └─ EstudoScreen (PAISAGEM, fase concluível + baú)
```
(O `NivelScreen` genérico está aposentado — categoria nova tem menu próprio.
Ver [`NOVA_CATEGORIA.md`](NOVA_CATEGORIA.md).)
- Só a **EstudoScreen** gira: força paisagem no `initState` e **garante paisagem
  no `dispose`** (o app todo é deitado — ver `main.dart`; nunca restaura retrato).
  Vale o mesmo para telas de jogo em paisagem (ex.: quiz das posições).

## Modelo de dados
- **`Categoria`** e **`Nivel`** são `enum`s (`models/categoria.dart`) que carregam rótulo,
  emoji e cor — a UI lê tudo daí (nada de string/cor solta nas telas).
- **`Palavra`** (`models/palavra.dart`) guarda **`silabas: List<String>`** (não só o texto):
  - `texto` = `silabas.join()` (é o que a tela mostra, em CAIXA ALTA);
  - `nivelSilabas` = `silabas.length` (define o nível);
  - `sub` = subcategoria futura (opcional), **já pré-preenchida** no banco.

## ➕ Criar CATEGORIA nova (Fácil/Médio/Difícil + Temas + Coleção)
Processo fechado em [`NOVA_CATEGORIA.md`](NOVA_CATEGORIA.md) (aprendido no Espaço,
v0.91.0 → v0.96.0) — **siga-o do início ao fim**. Categoria de **Contas/matemática**
tem processo próprio: [`NOVA_CONTA.md`](NOVA_CONTA.md) (molde Multiplicação).
Resumo (palavras): enum em `categoria.dart` →
palavras por sílabas + frases no banco → menu próprio com 4 cenas
(`NivelScreen` genérico aposentado) + Selecionar → 4 temas com foto, anéis e
coleção → fiação no `EstudoScreen` → testes (contagem, cobertura dos temas, widget
sem `pumpAndSettle` nos Temas).

## ➕ Adicionar/editar PALAVRAS (o mais comum)
Tudo em `services/banco_palavras.dart`. Uma palavra = uma lista de sílabas:
```dart
Palavra(['ca', 'va', 'lo'], Categoria.animais, sub: 'terrestre'),
```
- O **nível** sai do nº de sílabas (1–2 = fácil, 3 = média, 4 = difícil). Não há campo de nível.
- Nomes próprios: inicial maiúscula nas sílabas (`['Da', 'vi']`) — a tela deixa tudo em
  CAIXA ALTA na exibição, mas o dado guarda a forma correta (útil p/ o futuro).
- **Cada palavra nova exige 1 frase** em `services/banco_frases.dart` (chave `categoria|texto|tema|habitat|regiao`; 3–7 palavras, contendo a palavra-alvo; sem duplicata) — o `banco_frases_test` reprova palavra sem frase e frase órfã. Processo completo: `NOVA_CATEGORIA.md` §3.
- Rode a suíte (`flutter test --concurrency=1`, pelo `PROTOCOLO_VPS.md`). O teste reprova:
  - sílaba vazia;
  - palavra com nº de sílabas fora de 1–6 (com 5 ou 6, fica sem nível e só entra por Temas e Selecionar);
  - duplicata na mesma categoria+nível;
  - `sub` fora do conjunto previsto.

## ➕ Ativar as SUBCATEGORIAS (fase futura)
O campo `sub` **já existe e já vem preenchido**:
- animais: `aquatico` | `terrestre` | `voador`
- nomes: `menino` | `menina`
- objetos: `casa` | `rua`
Para usar: no menu da categoria, antes de abrir o Estudo (o `NivelScreen` genérico está
aposentado), adicione um filtro por `sub` e passe-o ao `palavrasDe(...)` (crie uma variante que
também filtre por `sub`).
Nenhuma reescrita do banco é necessária.

## ➕ Adicionar/trocar IMAGEM ou FUNDO
Ver [`IMAGENS.md`](IMAGENS.md) (convenções + tabela de fundos) e as skills `adicionar-imagem` / `fundos-do-app`. Palavra não tem imagem; o fundo é por nível (`fundoImagem` do `EstudoScreen`).

## ➕ Adicionar uma TELA/feature
- Pasta `features/<x>/`, tela `StatelessWidget` ou `StatefulWidget`. Dados e persistência ficam
  num serviço em `services/` (ex.: XP e moedas em `ProgressoRepository`). O Riverpod está montado,
  mas sem uso (AGENTS §2).
- Navegação por `Navigator.push(MaterialPageRoute(...))`.
- O app todo é deitado (`main.dart`). Se uma tela precisar forçar a orientação, siga o molde da
  EstudoScreen: paisagem no `initState` e de novo no `dispose`.

## Gamificação (feita na v0.10.0)
- `services/progresso_repository.dart` com `shared_preferences` (fonte da verdade local): XP, moedas,
  acertos e erros. As chaves têm sufixo `_v1`; renomear apaga o progresso no aparelho (AGENTS §2).
- Ganho de moeda é evento de UI (ex.: acerto, fim de fase): a tela chama o serviço
  (`ProgressoRepository.registrarAcerto`).

## Modo Microfone (feito na v0.77.0) — ver IDEIAS
- `speech_to_text` (ouvir a criança) + `flutter_tts` (falar a palavra ao errar). Permissão de
  microfone no `AndroidManifest`. Matching **tolerante** (sem acento, distância curta).
  **3 tentativas**; nunca trava. Está em `services/voz.dart` (ouvir) e `services/reconhecimento.dart`
  (comparação), ligado na `EstudoScreen`.

## Tema
- Tema **escuro único** por enquanto (`theme/app_theme.dart` → `buildAppTheme()`), lido via
  `AppColors`. Um seletor claro/escuro pode entrar depois; por isso cor nova vai para o `AppColors`
  (ainda há cor solta antiga nas telas: AGENTS §2).
