import 'package:flutter_tts/flutter_tts.dart';

class PronunciationService {
  static final FlutterTts _flutterTts = FlutterTts();

  static Future<void> speak(String text, {String language = 'en-US'}) async {
    await _flutterTts.setLanguage(language);
    await _flutterTts.setPitch(1.0);
    await _flutterTts.speak(text);
  }
}
