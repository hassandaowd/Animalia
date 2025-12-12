import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  final FlutterTts _tts = FlutterTts();

  TtsService() {
    _tts.setSpeechRate(0.42); // friendly pace
    _tts.setVolume(1.0);
    _tts.setPitch(1.0);
    // Optionally set iOS/Android voice further here
  }

  Future<void> speak(String text, {String lang = 'en-US'}) async {
    try {
      await _tts.setLanguage(lang);
      await _tts.speak(text);
    } catch (e) {
      // ignore or log
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (e) {}
  }
}