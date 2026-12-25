"""Generate vectors with the upstream GPT-2 encoder.py and official assets.

Usage: python tool/generate_reference_vectors.py /path/to/reference
The reference directory must contain encoder.py, encoder.json, and vocab.bpe,
obtained separately from OpenAI; install Python's regex dependency first.
"""
import json
import pathlib
import random
import sys

reference = pathlib.Path(sys.argv[1])
sys.path.insert(0, str(reference.resolve()))
from encoder import Encoder  # upstream reference, not package code

mapping = json.loads((reference / "encoder.json").read_text(encoding="utf-8"))
merges = [
    tuple(row.split())
    for row in (reference / "vocab.bpe").read_text(encoding="utf-8").splitlines()[1:]
]
encoder = Encoder(mapping, merges)
texts = [
    "", "This is a test", "Hello World!", " leading and trailing  ",
    "\t\n\r\x00", "\u00a0\u2003\u2028\u2029", "你好，世界！",
    "مرحبا بالعالم", "café naïve Noël", "😀🚀🌍", "👩🏽‍💻", "e\u0301",
    "I'm sure we're not!", "DON'T WE'RE I'LL", "123 456\n789",
    "<|endoftext|>", '"quoted" \\backslash $dollar',
    "".join(chr(i) for i in range(32)), "a\x7fb", "Python\tDart\nFlutter",
    "ภาษาไทย", "日本語", "한국어", "Hello\r\nWorld",
    "hello\u0085world", "a\ufeffb", " \u0085\ufeff\n hi",
]
rng = random.Random(731)
alphabet = list(" abcABC0123\t\r\n,.!?”—éü你好عرب😀🚀\u0301\u00a0")
texts += [
    "".join(rng.choice(alphabet) for _ in range(rng.randint(0, 60)))
    for _ in range(64)
]
fixtures = [{"text": text, "tokens": encoder.encode(text)} for text in texts]
pathlib.Path("test/reference_vectors.json").write_text(
    json.dumps(fixtures, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
)
