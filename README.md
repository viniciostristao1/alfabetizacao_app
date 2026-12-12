# Primeiras Palavras

App Flutter para uma criança **aprender a ler**:
- 11 categorias: Animais, Objetos, Alimentos, Nomes, Espaço, Contas, Escrever, Historinhas, Jogo da Velha, Futebol e Caça-Palavras;
- níveis por sílabas (Fácil/Média/Difícil);
- palavras grandes em tela deitada;
- áudio (voz e microfone) e moedas/XP.

Tema escuro. Offline. Estado atual: `AGENTS.md` §7; referência do app: §8.

**Comece por [`AGENTS.md`](AGENTS.md)** (regras, estado atual e referência do app). Padrões em
[`ARQUITETURA.md`](ARQUITETURA.md), imagens e fundos em [`IMAGENS.md`](IMAGENS.md) e futuro em [`IDEIAS.md`](IDEIAS.md).

## Rodar e verificar
Na VPS, antes de tudo: [`PROTOCOLO_VPS.md`](PROTOCOLO_VPS.md) (memória livre, um comando por vez).
```bash
cd app
/root/flutter/bin/flutter pub get
/root/flutter/bin/flutter analyze lib/ test/
/root/flutter/bin/flutter test --concurrency=1
cd .. && python3 scripts/guarda_docs.py   # confere os docs
```
O APK sai pela CI (`.github/workflows/build-apk.yml`), nunca por build local.
