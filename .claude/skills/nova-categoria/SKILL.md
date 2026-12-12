---
name: nova-categoria
description: Cria uma categoria nova no Primeiras Palavras seguindo o processo fechado, de palavras (níveis, Temas, Selecionar e Coleção; NOVA_CATEGORIA.md) ou de contas (NOVA_CONTA.md). Pede ao dono antes o que falta e fecha com testes. Usar quando o dono pedir uma categoria ou um tipo de conta novo ("cria a categoria X"). Não usar para só acrescentar palavras numa categoria que já existe (ARQUITETURA.md), para imagem nova (adicionar-imagem) nem para publicar (publicar-davi).
---

# Categoria nova — Primeiras Palavras

**Fonte da verdade:**
- `NOVA_CATEGORIA.md` (palavras) e `NOVA_CONTA.md` (contas);
- o `AGENTS.md` §2 (armadilhas) e o `PROTOCOLO_VPS.md`.

Esta skill garante a ordem e lembra as armadilhas. Se divergir desses arquivos, valem eles, e a skill é corrigida.

## 0. Portão
- **Escolher o processo:** palavras → `NOVA_CATEGORIA.md`; conta (soma, multiplicação…) → `NOVA_CONTA.md`. Ler o arquivo inteiro antes.
- **Pedir ao dono, de uma vez, só o que falta** do §0 do processo: nome, emoji e cor, palavras, imagens, temas, prêmios. Sem isso, não começar; foi o que fez o Espaço voltar várias vezes.

## 1. Fazer, na ordem do processo
- Seguir as seções do processo do início ao fim, sem reinventar.
- **Molde da tela de Temas:** `EspacoTemasScreen`, porque só nela o controle do anel nasce no `initState` (AGENTS §2). Se as telas de Temas já tiverem sido juntadas numa só (AGENTS §1), usar a tela comum e só passar os dados da categoria.
- **Imagens do dono:** skill `adicionar-imagem` (JPG 90, original em `docs/imagens_originais/`, pubspec).

## 2. Conferir
- Os testes que o processo pede (NOVA_CATEGORIA §11 ou NOVA_CONTA §7). Sem `pumpAndSettle` na tela de Temas, porque o anel pulsa sem parar.
- `flutter analyze lib/ test/` e `flutter test --concurrency=1`, um comando por vez (PROTOCOLO_VPS).
- `python3 scripts/guarda_docs.py` imprime "ok".

## 3. Fechar
- Versão (`pubspec` + `kVersao`), uma linha no `ATUALIZACOES.md`, nota no `APRENDIZADOS.md` e §7 do AGENTS.
- Commit local, por caminho.
- Push e release só com o "pode executar" do dono (AGENTS §4), pela skill `publicar-davi`.

## Armadilhas já vistas
- **Sem `fundoImagem`,** o Estudo cai no fundo preto (NOVA_CATEGORIA §5).
- **Asset fora do `app/pubspec.yaml`** não embarca no APK.
- **Palavra nova sem frase** reprova o `banco_frases_test` (NOVA_CATEGORIA §3).
- **Foto dos Temas nova:** medir o aspecto (`k…FotoAspect`) e conferir os anéis numa prévia (AGENTS §2).
