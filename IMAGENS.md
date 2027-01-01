# IMAGENS.md — como imagens e fundos funcionam (Primeiras Palavras)

Descoberto em 2026-12-01. Resumo curto; detalhes de categoria nova em `NOVA_CATEGORIA.md`.

## Regras
- **Palavras NÃO têm imagem** (só texto — decisão de origem). `Palavra` não tem campo de imagem.
  A imagem pertence ao **nível/tela** e entra como `fundoImagem` no `EstudoScreen`.
- **Pastas/nomes:** `app/assets/<categoria>/<categoria>_<facil|medio|dificil|temas>.png`,
  `<categoria>_temas_foto.png` (fundo dos Temas); fundos de tela: `home/`, `contas/`, `caca/`, `colecao/`.
  HD novo = sufixo `_hd` (ex.: `objetos_facil_hd.jpg`).
- **Todo asset precisa estar no `app/pubspec.yaml`** (uma linha por arquivo) — senão não embarca.
- **Original:** upload cai na RAIZ do repo (raiz não embarca). Mover com `git mv` para
  `docs/imagens_originais/` (fundo de nível → `fundos_hd_niveis/<categoria>_<nivel>_original.png`, nome claro; hash do upload anotado no README de lá) + linha na tabela. Nunca deixar cópia na raiz. Capturas de teste/antes-depois ficam em `docs/screenshots/<versao>/`.
- **Peso:** fundo = JPG qualidade 90, largura ≤ 1672 (≈ 0,4–0,6 MB). PNG de 2–3 MB só se houver transparência. Os 4 fundos de tela (Home, Contas, Caça, Coleções) viraram JPG 90 na v0.106.19 (−8,3 MB no APK).
- **Integrar upload de fundo de nível: `python3 scripts/imagem_hd.py <upload> <categoria> <nivel>`** (skill `adicionar-imagem`) — faz git mv do original, JPG 90/1672 px, pubspec, README e o `Nivel.X` do menu.
- **Teste:** `test/fundos_hd_assets_test.dart` é genérico (todo `*_hd.jpg` e todo `*_fundo.jpg`: no pubspec, ≤ 1 MB, ≤ 1672 px, usado em `lib/`; e nenhum `*_fundo.png` em `assets/`); por nível, só o teste de widget (molde `test/espaco_hd_test.dart`).

## Como cada fundo é escolhido
| Onde | Arquivo/origem | Escolha |
|---|---|---|
| Estudo (palavras/frases) | `fundoImagem` passado pelo menu da categoria | botão de fundo: preto/branco/bege escuro/bege claro/**Imagem**; Imagem = `BoxFit.cover` + véu preto 0.12; sem `fundoImagem` cai no preto |
| Card do menu da categoria | `<cat>_facil/medio/dificil/temas.png` | `_CenaBotao` em `menu_categoria/menu_categoria_screen.dart` (`BoxFit.cover`) |
| Contas: soma / subtração / multiplicação (estudo) | `contas_soma_hd.jpg` (mar), `contas_subtracao_hd.jpg` (deserto), `contas_multiplicacao_hd.jpg` (floresta) | `contas/cena_conta.dart`, pela operação de cada conta; divisão ainda sem arte (preto) |
| Futebol Fácil/Médio/Difícil (estudo) | `futebol_facil_hd.jpg`, `futebol_medio_hd.jpg`, `futebol_dificil_hd.jpg` | `futebol_menu_screen.dart` `fundoDoNivel` |
| Espaço Fácil/Médio/Difícil (estudo) | `espaco_facil_hd.jpg`, `espaco_medio_hd.jpg`, `espaco_dificil_hd.jpg` | `espaco_menu_screen.dart` `fundoDoNivel` |
| Alimentos Fácil/Médio/Difícil (estudo) | `alimentos_facil_hd.jpg`, `alimentos_medio_hd.jpg`, `alimentos_dificil_hd.jpg` | `alimentos_menu_screen.dart` `fundoDoNivel` |
| Fácil/Médio/Difícil de Objetos (estudo) | `objetos_facil_hd.jpg`, `objetos_medio_hd.jpg`, `objetos_dificil_hd.jpg` | `objetos_menu_screen.dart` `fundoDoNivel` |
| Temas (fases) | `<cat>_temas_foto.png` | `<cat>/temas_screen.dart` (`BoxFit.fill` + aspect) |
| Animais | `habitat_*.jpg`, `mapa_animais.jpg`, `mapa_mundi.jpg` | `_fundoImagemHabitat()` |
| Animais › Ártico, Savana, Selva, Aquático e Aves/Fazenda (estudo) | `habitat_artico_hd.jpg`, `habitat_savana_hd.jpg`, `habitat_selva_hd.jpg`, `habitat_aquatico_hd.jpg`, `habitat_aves_hd.jpg` (Aves e Fazenda dividem a mesma) | `habitat_map_screen.dart` `_fundoImagemHabitat()`; a célula do mapa (`_assetFor`) segue com os recortes `habitat_artico.jpg` / `habitat_savana.jpg` / `habitat_selva.jpg` / `habitat_aquatico.jpg` / `habitat_aves.jpg` |
| Home / Contas (menu) / Caça (menu e jogo) / Coleções | `home_fundo.jpg`, `contas_fundo.jpg`, `caca_fundo.jpg`, `colecao_fundo.jpg` (JPG 90 desde a v0.106.19) | cada tela, `cover` + véu |

## Pendências
- Divisão (Contas) não tem cena.
- Nomes ainda usam o recorte pequeno (~500 px) como fundo do Estudo.
