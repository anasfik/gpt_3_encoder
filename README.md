# GPT-3 Encoder for Dart

Unofficial, dependency-free, offline Dart implementation of the **legacy GPT-2 byte-pair encoder** used by early GPT-3 models (r50k-compatible ordinary-text token IDs). No API key, model call, filesystem asset path, or network connection is required at runtime.

This package does **not** tokenize newer GPT model families (e.g. cl100k_base or o200k_base), implement modern tiktoken special-token settings, or calculate chat-message overhead. Match the tokenizer to your model explicitly.

## Usage

```dart
import 'package:gpt_3_encoder/gpt_3_encoder.dart';

void main() {
  final encoder = GPT3Encoder.instance;
  final tokens = encoder.encode('Hello World!');
  print(tokens); // [15496, 2159, 0]
  print(encoder.decode(tokens)); // Hello World!
}
```

Decode complete token sequences; a single token may contain only part of a UTF-8 character, yielding a replacement character if decoded alone. Invalid token IDs throw an `ArgumentError`. Encoding literal `<|endoftext|>` treats it as ordinary text (as the original GPT-2 Python implementation does); decoding ID 50256 yields that spelling.

## Source and verification

The original `encoder.json` and `vocab.bpe` assets bundled here are unchanged. On 2026-12-25 their 50,257 token mappings were compared to the [official OpenAI GPT-2 124M encoder JSON](https://openaipublic.blob.core.windows.net/gpt-2/models/124M/encoder.json) and all were identical (JSON formatting differs); the [official ranked merges](https://openaipublic.blob.core.windows.net/gpt-2/models/124M/vocab.bpe) were byte-identical (50,000 entries). The [reference algorithm](https://github.com/openai/gpt-2/blob/master/src/encoder.py) and its [modified MIT license](LICENSE.openai-gpt2) are attributed to OpenAI; the Dart package retains its original [MIT license](LICENSE). See [fixture reproduction](tool/generate_reference_vectors.py).

The bundled data is generated into Dart source so native, compiled and JavaScript builds do not need to locate runtime files. The test suite checks exact asset parity as well as 91 reference vectors (including Unicode, whitespace, punctuation, and literal special-token spelling). Unicode versions in regex engines may differ for characters introduced after these fixtures; this is a legacy tokenizer, not a guarantee of all modern tokenizer behaviors.

```shell
dart pub get
dart run tool/generate_assets.dart --check
dart analyze --fatal-infos
dart test
```

When editing the source assets, run `dart run tool/generate_assets.dart`, review the generated changes, and verify parity before release.
