import 'dart:convert';

import 'core/bpe.dart';
import 'core/encoding_handler.dart';
import 'core/utils.dart';

/// Offline byte-pair encoder/decoder for the legacy GPT-2 vocabulary
/// used by early GPT-3 models (r50k-compatible).
///
/// Does not implement newer vocabularies or chat-message token accounting.
class GPT3Encoder {
  static final GPT3Encoder _instance = GPT3Encoder._();

  /// The shared encoder.
  static GPT3Encoder get instance => _instance;

  final _bpe = GPT3EncoderBpe();
  final _encodingHandler = GPT3EncoderHandler();

  /// Decodes [tokens] into text. Unknown IDs throw [ArgumentError].
  ///
  /// Decode the full sequence: a single token can contain only part of
  /// a UTF-8 character and produce a replacement character when decoded alone.
  String decode(List<int> tokens) {
    final bytes = <int>[];
    for (final token in tokens) {
      if (token < 0 || token >= _bpe.decoder.length) {
        throw ArgumentError.value(token, 'tokens', 'Unknown token ID');
      }
      for (final symbol in _bpe.decoder[token].split('')) {
        bytes.add(_encodingHandler.byteDecoder[symbol]!);
      }
    }
    return utf8.decode(bytes, allowMalformed: true);
  }

  /// Encodes ordinary [text] using legacy GPT-2 byte-pair encoding.
  ///
  /// Special token spellings in text are treated as ordinary text, matching
  /// the original GPT-2 Python encoder; this is not tiktoken's special-token API.
  List<int> encode(String text) {
    final tokens = <int>[];
    for (final match in GPT3EncoderUtils.pat.allMatches(text)) {
      final encoded = utf8.encode(match.group(0)!);
      final word = encoded.map((b) => _encodingHandler.byteEncoder[b]!).join();
      tokens.addAll(_bpe(word).split(' ').map((part) => _bpe.encoder[part]!));
    }
    return tokens;
  }

  GPT3Encoder._();
}
