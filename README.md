# Primeiras Palavras

App Flutter para uma criança **aprender a ler**: 11 categorias (Animais, Objetos, Alimentos, Nomes,
Espaço, Contas, Escrever, Historinhas, Jogo da Velha, Futebol, Caça-Palavras), níveis por sílabas
(Fácil/Média/Difícil), palavras grandes em tela deitada, áudio (voz e microfone) e moedas/XP.
Tema escuro. Offline. Estado atual e detalhes: `AGENTS.md` §7–§8.

**Comece por [`AGENTS.md`](AGENTS.md)** (regras, estado atual e referência do app) · padrões em
[`ARQUITETURA.md`](ARQUITETURA.md) · imagens/fundos em [`IMAGENS.md`](IMAGENS.md) · futuro em [`IDEIAS.md`](IDEIAS.md).

## Rodar / verificar
```bash
cd app
/root/flutter/bin/flutter pub get
/root/flutter/bin/flutter analyze lib/ test/
/root/flutter/bin/flutter test
```
