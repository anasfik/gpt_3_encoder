/// The case-sensitive pre-tokenization expression from OpenAI GPT-2.
abstract class GPT3EncoderUtils {
  static final pat = RegExp(
    r"'s|'t|'re|'ve|'m|'ll|'d| ?\p{L}+| ?\p{N}+| ?[^\p{White_Space}\p{L}\p{N}]+|\p{White_Space}+(?!\P{White_Space})|\p{White_Space}+",
    unicode: true,
    dotAll: true,
  );
}
