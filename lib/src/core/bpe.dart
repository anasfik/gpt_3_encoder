import '../data/embedded.dart' as data;

/// GPT-2 byte pair encoding using the bundled ranked merges.
///
/// Pair keys use a delimiter absent from the byte-to-Unicode alphabet.
class GPT3EncoderBpe {
  final Map<String, int> bpeRanks = {
    for (var i = 0; i < data.merges.length; i++) data.merges[i]: i,
  };
  final Map<String, int> encoder = {
    for (var i = 0; i < data.tokens.length; i++) data.tokens[i]: i,
  };
  final List<String> decoder = data.tokens;
  final Map<String, String> _cache = {};
  static const _cacheLimit = 4096;

  String call(String token) {
    if (token.isEmpty) return token;
    final cached = _cache[token];
    if (cached != null) return cached;

    var word = token.split('');
    while (word.length > 1) {
      int? bestRank;
      String? first;
      String? second;
      for (var i = 0; i < word.length - 1; i++) {
        final rank = bpeRanks['${word[i]} ${word[i + 1]}'];
        if (rank != null && (bestRank == null || rank < bestRank)) {
          bestRank = rank;
          first = word[i];
          second = word[i + 1];
        }
      }
      if (bestRank == null) break;

      final merged = <String>[];
      var i = 0;
      while (i < word.length) {
        if (word[i] == first && i + 1 < word.length && word[i + 1] == second) {
          merged.add(word[i] + word[i + 1]);
          i += 2;
        } else {
          merged.add(word[i++]);
        }
      }
      word = merged;
    }

    final result = word.join(' ');
    if (_cache.length >= _cacheLimit) _cache.clear();
    _cache[token] = result;
    return result;
  }
}
