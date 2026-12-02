import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guarda GENÉRICA dos fundos HD de nível (`assets/**/*_hd.jpg`, ver IMAGENS.md).
/// Vale para toda categoria futura: nada de teste de arquivo por categoria.
/// Reprova: HD fora do pubspec, > 1 MB, mais largo que 1672 px, ou sem uso no código.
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
  final hds = Directory('assets')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('_hd.jpg'))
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
    expect(hds.length, greaterThanOrEqualTo(10));
  });

  for (final f in hds) {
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
