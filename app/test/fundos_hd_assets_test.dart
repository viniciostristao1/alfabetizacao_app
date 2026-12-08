import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guarda GENÉRICA dos fundos em JPG (ver IMAGENS.md): os HD de nível
/// (`assets/**/*_hd.jpg`) e, desde a v0.106.19, os fundos de tela
/// (`*_fundo.jpg`: Home, Contas, Caça, Coleções).
/// Vale para toda categoria futura: nada de teste de arquivo por categoria.
/// Reprova: fundo fora do pubspec, > 1 MB, mais largo que 1672 px, sem uso no
/// código, ou um `*_fundo.png` de volta em `assets/` (PNG de 2–3 MB no APK).
const _limiteBytes = 1024 * 1024;
const _larguraMax = 1672;

/// Largura de um JPEG lendo o marcador SOFn (sem dependência de pacote).
int _larguraJpeg(File f) {
  final b = f.readAsBytesSync();
  var i = 2; // pula FFD8
  while (i + 9 < b.length) {
    if (b[i] != 0xFF) {
      i++;
      continue;
    }
    final m = b[i + 1];
    final isSof = m >= 0xC0 && m <= 0xCF && m != 0xC4 && m != 0xC8 && m != 0xCC;
    if (isSof) return (b[i + 7] << 8) | b[i + 8];
    i += 2 + ((b[i + 2] << 8) | b[i + 3]);
  }
  throw StateError('SOF não encontrado em ${f.path}');
}

void main() {
  final arquivos =
      Directory('assets').listSync(recursive: true).whereType<File>().toList();
  final fundos = arquivos
      .where((f) => f.path.endsWith('_hd.jpg') || f.path.endsWith('_fundo.jpg'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  final pubspec = File('pubspec.yaml').readAsStringSync();
  final codigo = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .map((f) => f.readAsStringSync())
      .join('\n');

  test('existem fundos HD (a guarda não pode passar vazia)', () {
    expect(fundos.where((f) => f.path.endsWith('_hd.jpg')).length,
        greaterThanOrEqualTo(10));
  });

  test('fundos de tela em JPG: os 4 existem e nenhum *_fundo.png voltou', () {
    expect(fundos.where((f) => f.path.endsWith('_fundo.jpg')).length,
        greaterThanOrEqualTo(4));
    final pngs = arquivos
        .where((f) => f.path.endsWith('_fundo.png'))
        .map((f) => f.path)
        .toList();
    expect(pngs, isEmpty,
        reason: 'fundo de tela em PNG pesa 2–3 MB: usar JPG 90 (IMAGENS.md)');
  });

  for (final f in fundos) {
    final rel = f.path.replaceAll(r'\', '/');
    test('$rel: no pubspec, ≤ 1 MB, ≤ $_larguraMax px, usado no código', () {
      expect(pubspec.contains(rel), isTrue, reason: 'falta no pubspec.yaml');
      expect(f.lengthSync(), lessThan(_limiteBytes), reason: 'passou de 1 MB');
      expect(_larguraJpeg(f), lessThanOrEqualTo(_larguraMax),
          reason: 'mais largo que $_larguraMax px');
      expect(codigo.contains(rel), isTrue,
          reason: 'asset HD órfão: nenhum .dart em lib/ usa $rel');
    });
  }
}
