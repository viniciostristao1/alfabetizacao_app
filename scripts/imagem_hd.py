#!/usr/bin/env python3
"""imagem_hd.py — integra um upload de fundo HD de NÍVEL (skill `adicionar-imagem`).

Uso (na raiz do repo, upload já na raiz — faça `git pull` antes):
    python3 scripts/imagem_hd.py <arquivo.png> <categoria> <nivel> [--dry-run] [--substituir]
    ex.: python3 scripts/imagem_hd.py file_0000....png nomes facil

categoria = pasta em app/assets/ (objetos, alimentos, espaco, futebol, nomes ...)
nivel     = facil | medio | dificil

Faz (sempre igual, conforme IMAGENS.md):
  1. `git mv` do original -> docs/imagens_originais/fundos_hd_niveis/<cat>_<nivel>_original.png
  2. JPG qualidade 90, largura 1672 -> app/assets/<cat>/<cat>_<nivel>_hd.jpg
  3. 1 linha no app/pubspec.yaml (depois do PNG do card)
  4. 1 linha na tabela de docs/imagens_originais/README.md (com o hash do upload)
  5. troca o `Nivel.X => '...png'` no *_menu_screen.dart da categoria (se achar UM lugar só)
O card do menu NÃO muda (o PNG antigo continua). NÃO mexe em versão, testes nem docs de
changelog — isso é com a skill/checklist (veja o que o script imprime no fim).
"""
import re
import shutil
import subprocess
import sys
from pathlib import Path

from PIL import Image

LARGURA = 1672
QUALIDADE = 90
LIMITE_KB = 1024
ENUM = {"facil": "facil", "medio": "media", "dificil": "dificil"}
ROTULO = {"facil": "Fácil", "medio": "Médio", "dificil": "Difícil"}

ROOT = Path(__file__).resolve().parent.parent


def sai(msg: str, cod: int = 1):
    print(f"ERRO: {msg}", file=sys.stderr)
    sys.exit(cod)


def git(*args: str) -> str:
    return subprocess.check_output(["git", "-C", str(ROOT), *args], text=True,
                                   stderr=subprocess.DEVNULL).strip()


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    dry = "--dry-run" in sys.argv
    subst = "--substituir" in sys.argv
    if len(args) != 3:
        print(__doc__)
        sys.exit(64)
    arq, cat, nivel = args
    if nivel not in ENUM:
        sai("nivel deve ser facil | medio | dificil")
    src = Path(arq)
    if not src.is_absolute():
        src = ROOT / arq
    if not src.exists():
        sai(f"{arq} não está na raiz do repo. Faça `git fetch && git pull --ff-only` e confira o nome.")
    pasta = ROOT / "app/assets" / cat
    card = pasta / f"{cat}_{nivel}.png"
    if not pasta.is_dir():
        sai(f"categoria '{cat}' não existe em app/assets/ (existentes: "
            f"{', '.join(sorted(p.name for p in (ROOT / 'app/assets').iterdir() if p.is_dir()))})")
    if not card.exists():
        sai(f"não achei o card atual {card.relative_to(ROOT)} — confira categoria/nivel")

    jpg = pasta / f"{cat}_{nivel}_hd.jpg"
    orig_dir = ROOT / "docs/imagens_originais/fundos_hd_niveis"
    orig = orig_dir / f"{cat}_{nivel}_original.png"
    if (jpg.exists() or orig.exists()) and not subst:
        sai(f"{jpg.relative_to(ROOT)} ou o original já existe. Use --substituir se é troca de arte.")

    im = Image.open(src).convert("RGB")
    w, h = im.size
    nh = round(h * LARGURA / w)
    peso_ant = src.stat().st_size / 1024
    print(f"→ {src.name}: {w}×{h}, {peso_ant/1024:.1f} MB  ⇒  {jpg.relative_to(ROOT)} {LARGURA}×{nh} JPG{QUALIDADE}")
    if abs(w / h - 2.2) > 0.25:
        print(f"  ⚠ proporção {w/h:.2f}:1 foge do ~2,2:1 dos outros fundos — confira a imagem (corte nas laterais?)")

    # 5) menu
    menus = [m for m in (ROOT / "app/lib/features" / cat).glob("*menu*screen.dart")] if (ROOT / "app/lib/features" / cat).is_dir() else []
    padrao = f"Nivel.{ENUM[nivel]} => 'assets/{cat}/{cat}_{nivel}.png'"
    achados = [m for m in menus if padrao in m.read_text()]

    # README
    readme = ROOT / "docs/imagens_originais/README.md"
    hash_up = re.search(r"file_([0-9a-f]{18})", src.name)
    tag = f" (upload `file_{hash_up.group(1)}…`)" if hash_up else f" (upload `{src.name}`)"
    linha_readme = (f"| `fundos_hd_niveis/{cat}_{nivel}_original.png`{tag} ({w}×{h}) | "
                    f"`assets/{cat}/{cat}_{nivel}_hd.jpg` ({LARGURA}×{nh}, JPG {QUALIDADE}) | "
                    f"**{cat.capitalize()} › {ROTULO[nivel]}** fundo do Estudo (HD) |")

    pub = ROOT / "app/pubspec.yaml"
    alvo_pub = f"    - assets/{cat}/{cat}_{nivel}.png\n"
    nova_pub = f"    - assets/{cat}/{cat}_{nivel}_hd.jpg\n"

    if dry:
        print("DRY-RUN — nada alterado. Faria:")
        print(f"  git mv {src.name} {orig.relative_to(ROOT)}")
        print(f"  pubspec: + {nova_pub.strip()}")
        print(f"  README: + {linha_readme[:100]}…")
        print(f"  menu: {'trocaria em ' + achados[0].relative_to(ROOT).as_posix() if len(achados) == 1 else 'MANUAL (padrão não achado em 1 arquivo)'}")
        return

    # 1) original
    orig_dir.mkdir(parents=True, exist_ok=True)
    try:
        git("ls-files", "--error-unmatch", str(src.relative_to(ROOT)))
        git("mv", "-f", str(src.relative_to(ROOT)), str(orig.relative_to(ROOT)))
    except subprocess.CalledProcessError:
        shutil.move(str(src), str(orig))
        git("add", str(orig.relative_to(ROOT)))
    # 2) derivado
    im.resize((LARGURA, nh), Image.LANCZOS).save(jpg, quality=QUALIDADE, optimize=True)
    kb = jpg.stat().st_size / 1024
    print(f"✓ JPG gerado: {kb:.0f} KB")
    if kb > LIMITE_KB:
        print(f"  ⚠ passou de {LIMITE_KB} KB — o teste fundos_hd_assets_test vai reprovar; reduza a qualidade/largura")
    # 3) pubspec
    txt = pub.read_text()
    if nova_pub in txt:
        print("• pubspec já tinha a linha")
    elif alvo_pub in txt:
        pub.write_text(txt.replace(alvo_pub, alvo_pub + nova_pub, 1))
        print("✓ pubspec: linha adicionada")
    else:
        print(f"⚠ MANUAL: não achei '{alvo_pub.strip()}' no pubspec — registre {nova_pub.strip()}")
    # 4) README
    linhas = readme.read_text().split("\n")
    if not any(f"{cat}_{nivel}_hd.jpg" in l and l.startswith("|") for l in linhas):
        idx = max(i for i, l in enumerate(linhas) if l.startswith("| `"))
        linhas.insert(idx + 1, linha_readme)
        readme.write_text("\n".join(linhas))
        print("✓ README dos originais: linha adicionada")
    else:
        print("• README já tinha a linha")
    # 5) menu
    if len(achados) == 1:
        m = achados[0]
        m.write_text(m.read_text().replace(padrao, f"Nivel.{ENUM[nivel]} => 'assets/{cat}/{cat}_{nivel}_hd.jpg'", 1))
        print(f"✓ {m.relative_to(ROOT)}: Nivel.{ENUM[nivel]} agora usa o HD")
    else:
        print(f"⚠ MANUAL: ligue 'assets/{cat}/{cat}_{nivel}_hd.jpg' como fundoImagem do nível "
              f"{ROTULO[nivel]} em app/lib/features/{cat}/ (padrão '{padrao}' não achado em 1 arquivo)")

    print("\nFALTA (checklist da skill adicionar-imagem):")
    print(" [ ] linha da categoria na tabela de IMAGENS.md + tirar da lista de Pendências")
    print(" [ ] teste de widget do nível (molde: app/test/espaco_hd_test.dart) — o de asset é genérico")
    print(" [ ] versão (pubspec + util/versao.dart), ATUALIZACOES.md, APRENDIZADOS.md")
    print(" [ ] flutter analyze + flutter test (PROTOCOLO_VPS: 1 por vez, --concurrency=1)")
    print(" [ ] commit local; publicar só com 'pode executar' (skill publicar-davi); ponte (skill ponte-muse)")


if __name__ == "__main__":
    main()
