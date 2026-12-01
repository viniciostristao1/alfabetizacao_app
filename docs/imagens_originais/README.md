# Imagens Originais — Jogo do Davi

Originais enviadas (upload) antes de serem recortadas/otimizadas para `app/assets/`.
Não são usadas diretamente pelo app — são a **fonte** para gerar os assets finais.

| Arquivo original | Onde virou asset | Uso atual |
|---|---|---|
| `file_00000000e354820eb45010595305fc39.png` (1536×1024) | — | — |
| `file_00000000198c820e82a90e650f7cb448.png` (1536×1024) | — | — |
| `file_00000000de2c820e81b0ea77b83121e7.png` (1672×941) | `assets/habitats/mapa_mundi.jpg` / `mapa_animais.jpg` | Mapas |
| `1787616789192.png` | — | — |
| `1787617182584.png` | — | — |
| `file_0000000035d8820e9879ae2fd63481e4.png` (1536×1024) | `assets/nomes/nomes_*.png` | Nomes (4 cenas) |
| `file_000000009cb8820ea5a8dded3acde31c.png` (1536×1024) | `assets/nomes/nomes_temas_foto.png` | Nomes > Temas |
| `file_000000007a64820e9057a288b79cdc6c.png` (1679×937) | `assets/habitats/mapa_mundi.jpg` | Mapa-múndi HD |
| `file_000000006ee8820ebe063e4bfb147152.png` (1536×1024) | `assets/alimentos/alimentos_*.png` | Alimentos (4 cenas) |
| `file_000000004db8820eb74210682d50195d.png` (1536×1024) | `assets/alimentos/alimentos_temas_foto.png` | Alimentos > Temas |
| `file_000000007ab4820eb2380c8508269598.png` (1672×941) | `assets/contas/contas_fundo.png` | **Contas** fundo |
| `file_000000003ea0820e924a07e70ac3497a.png` (1672×941) | `assets/home/home_fundo.png` | **Home** fundo |
| `file_0000000095dc820ead5ca74e8c45cd98.png` (1672×941) | `assets/colecao/colecao_fundo.png` | **Coleções** fundo (4 telas) |
| `file_00000000ff68820e9e7731c40e35d12c.png` (1536×1024) | `assets/habitats/habitat_*.jpg` (6× 512×512) | **Animais** habitats com gutters removidos |
| `file_00000000c048820eb88600e0ca76ccc5.png` (1870×841) | `assets/objetos/objetos_facil_hd.jpg` (1672×751, JPG 90) | **Objetos › Fácil** fundo do Estudo (HD) |
| `file_000000002b30820e87d8c67241112ff9.png` (1869×842) | `assets/objetos/objetos_medio_hd.jpg` (1672×753, JPG 90) | **Objetos › Médio** fundo do Estudo (HD) |
| `file_000000009c68820e927ddb516761f4a7.png` (1870×841) | `assets/objetos/objetos_dificil_hd.jpg` (1672×751, JPG 90) | **Objetos › Difícil** fundo do Estudo (HD) |
| `file_0000000048b8820e9c738952343fe36e.png` (1870×841) | `assets/alimentos/alimentos_facil_hd.jpg` (1672×751, JPG 90) | **Alimentos › Fácil** fundo do Estudo (HD, horta) |
| `file_00000000bdcc820ea04eccc046f787e4.png` (1870×841) | `assets/alimentos/alimentos_medio_hd.jpg` (1672×751, JPG 90) | **Alimentos › Médio** fundo do Estudo (HD, fazenda) |
| `file_000000008dd4820e9658c14baa163938.png` (1870×841) | `assets/alimentos/alimentos_dificil_hd.jpg` (1672×751, JPG 90) | **Alimentos › Difícil** fundo do Estudo (HD, ordenha/trator) |
| `file_00000000bef0820ea335a5def82514f4.png` (1881×836) | `assets/espaco/espaco_facil_hd.jpg` (1672×743, JPG 90) | **Espaço › Fácil** fundo do Estudo (HD, astronauta) |
| `file_00000000fea0820e911df7e55df6ad8a.png` (1870×841) | `assets/espaco/espaco_medio_hd.jpg` (1672×751, JPG 90) | **Espaço › Médio** fundo do Estudo (HD, foguete e planetas) |
| `file_0000000084bc820e9c67296645fd6f2d.png` (1869×842) | `assets/espaco/espaco_dificil_hd.jpg` (1672×753, JPG 90) | **Espaço › Difícil** fundo do Estudo (HD, robô e antena) |
| `file_000000001bc8820ebfc7f5b91f124a1c.png` (1869×842) | `assets/futebol/futebol_facil_hd.jpg` (1672×753, JPG 90) | **Futebol › Fácil** fundo do Estudo (HD, pelada) |

> Fluxo: original → recorte PIL em `app/assets/<feature>/` → declarado em `app/pubspec.yaml` → `Image.asset` com `BoxFit.cover` + véu `0.22`.
> Não apague os originais — servem de backup para re-corte.
