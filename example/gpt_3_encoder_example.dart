import 'package:gpt_3_encoder/gpt_3_encoder.dart';

void main() {
  final encoder = GPT3Encoder.instance;
  const text = 'Hello World!';
  final tokens = encoder.encode(text);
  print('Your text contains ${tokens.length} tokens: $tokens');
  print(encoder.decode(tokens));
}
