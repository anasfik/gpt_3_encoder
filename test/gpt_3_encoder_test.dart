import 'dart:convert';
import 'dart:io';

import 'package:gpt_3_encoder/gpt_3_encoder.dart';
import 'package:gpt_3_encoder/src/core/encoding_handler.dart';
import 'package:gpt_3_encoder/src/data/embedded.dart' as data;
import 'package:test/test.dart';

void main() {
  final encoder = GPT3Encoder.instance;

  test('original deterministic fixture', () {
    expect(encoder.encode('This is a test'), [1212, 318, 257, 1332]);
    expect(encoder.decode([1212, 318, 257, 1332]), 'This is a test');
    expect(encoder.decode([1212]), 'This');
    expect(encoder.decode([318]), ' is');
    expect(encoder.decode([257]), ' a');
    expect(encoder.decode([1332]), ' test');
  });

  test('reference token vectors and complete-sequence round trips', () {
    final fixtures = jsonDecode(
      File('test/reference_vectors.json').readAsStringSync(),
    ) as List;
    expect(fixtures, hasLength(91));
    for (final fixture in fixtures) {
      final text = fixture['text'] as String;
      final tokens = (fixture['tokens'] as List).cast<int>();
      expect(encoder.encode(text), tokens, reason: text);
      expect(encoder.decode(tokens), text, reason: text);
    }
  });

  test('embedded vocabulary and ranked merges exactly match source assets', () {
    final source = (jsonDecode(File('encoder.json').readAsStringSync()) as Map)
        .cast<String, int>();
    expect(data.tokens, hasLength(50257));
    expect(data.merges, hasLength(50000));
    for (final entry in source.entries) {
      expect(data.tokens[entry.value], entry.key);
    }
    expect(data.merges, File('vocab.bpe').readAsLinesSync().skip(1).toList());
  });

  test('all 256 bytes map and reverse without collisions', () {
    final handler = GPT3EncoderHandler();
    expect(handler.byteEncoder, hasLength(256));
    expect(handler.byteDecoder, hasLength(256));
    for (var b = 0; b < 256; b++) {
      expect(handler.byteDecoder[handler.byteEncoder[b]], b);
    }
  });

  test('empty and special-token behavior', () {
    expect(encoder.encode(''), isEmpty);
    expect(encoder.decode([]), isEmpty);
    expect(encoder.decode([50256]), '<|endoftext|>');
    expect(encoder.encode('<|endoftext|>'), isNot([50256]));
  });

  test('invalid IDs fail clearly; partial UTF-8 decodes with replacement', () {
    expect(() => encoder.decode([-1]), throwsArgumentError);
    expect(() => encoder.decode([50257]), throwsArgumentError);
    expect(encoder.decode(encoder.encode('😀')), '😀');
    expect(encoder.decode([encoder.encode('😀').first]), contains('\uFFFD'));
  });
}
