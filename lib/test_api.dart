import 'package:flutter_gemma/flutter_gemma.dart';

void main() {
  final gemma = FlutterGemma();
  print('Gemma: $gemma');
  final msg = Message(text: 'hello', isUser: true);
  print('Message: $msg');
}
