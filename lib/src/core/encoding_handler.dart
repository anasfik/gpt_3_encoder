/// Reversible mapping of all 256 bytes to the GPT-2 alphabet.
class GPT3EncoderHandler {
  final Map<int, String> byteEncoder = bytesToUnicode();
  late final Map<String, int> byteDecoder = {
    for (final entry in byteEncoder.entries) entry.value: entry.key,
  };

  static Map<int, String> bytesToUnicode() {
    final bytes = [
      for (var i = 33; i <= 126; i++) i,
      for (var i = 161; i <= 172; i++) i,
      for (var i = 174; i <= 255; i++) i,
    ];
    final symbols = [...bytes];
    var n = 0;
    for (var b = 0; b < 256; b++) {
      if (!bytes.contains(b)) {
        bytes.add(b);
        symbols.add(256 + n++);
      }
    }
    return {
      for (var i = 0; i < bytes.length; i++)
        bytes[i]: String.fromCharCode(symbols[i]),
    };
  }
}
