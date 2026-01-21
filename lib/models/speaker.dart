import 'package:flutter_tts/flutter_tts.dart';

class SpeakControl {
  FlutterTts _flutterTts = FlutterTts();

  Future<void> configureTts() async {
    await _flutterTts.setLanguage("es-ES");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setPitch(1.0);
    await _flutterTts.setVoice({"name": "es-es-x-eed-local", "locale": "es-ES"});
  }

  void speak(String text) async{
    _flutterTts.speak(text);
  }

}