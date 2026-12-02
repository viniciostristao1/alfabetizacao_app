# Assets — Jogo do Davi

```
app/assets/
  habitats/   mapa_animais.jpg, mapa_mundi.jpg, mapa_animais_fonte.png
  objetos/    objetos_facil/medio/dificil/temas + temas_foto
  alimentos/  alimentos_facil/medio/dificil/temas + temas_foto
  nomes/      nomes_facil/medio/dificil/temas + temas_foto
  contas/     contas_fundo.png  (file_000000007ab4820e...)
  home/       home_fundo.png    (file_000000003ea08...)
  colecao/    colecao_fundo.png (file_0000000095dc...)
  icon/       logo.png, logo_fonte.png, logo_foreground.png
```

Declarados em `app/pubspec.yaml` → `flutter/assets`.
Originais em `docs/imagens_originais/` (não vão pro APK; fundos HD em `fundos_hd_niveis/`).

> Convenções (nomes, `_hd.jpg`, pubspec, peso, onde ficam os originais): ver `IMAGENS.md` na raiz do repo. Fundos HD por nível: `objetos/`, `alimentos/`, `espaco/` (Fácil/Médio/Difícil) e `futebol/` (Fácil) em `<categoria>_<nivel>_hd.jpg`.
