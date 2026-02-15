import 'dart:async';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

class VoiceService {
  final SpeechToText _speechToText = SpeechToText();
  final FlutterTts _flutterTts = FlutterTts();

  bool _isInitialized = false;

  Future<bool> init() async {
    if (_isInitialized) return true;
    try {
      print("Initializing SpeechToText...");
      // Add a timeout to avoid infinite hanging on some devices/emulators
      _isInitialized = await _speechToText
          .initialize(
            onError: (e) => print("SpeechToText Error: $e"),
            onStatus: (s) => print("SpeechToText Status: $s"),
          )
          .timeout(
            const Duration(seconds: 5),
            onTimeout: () {
              print("SpeechToText initialization timed out.");
              return false;
            },
          );

      if (_isInitialized) {
        await _flutterTts.setLanguage("en-US");
        await _flutterTts.setSpeechRate(0.5);
        await _flutterTts.setVolume(1.0);
        await _flutterTts.setPitch(1.0);
      }
      return _isInitialized;
    } catch (e) {
      print("VoiceService Init Failed: $e");
      return false;
    }
  }

  Future<void> startListening({
    required Function(String) onResult,
    required Function() onDone,
  }) async {
    if (!_isInitialized) await init();

    await _speechToText.listen(
      onResult: (result) {
        if (result.finalResult) {
          onResult(result.recognizedWords);
          onDone(); // Or wait for silence? logic implies 'done' on final result
        }
      },
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 3),
      partialResults: true, // Enable this to see words as you speak
      localeId: "en_US",
      cancelOnError: true,
      listenMode: ListenMode.dictation,
    );
  }

  Future<void> stopListening() async {
    await _speechToText.stop();
  }

  Future<void> speak(String text, {Function()? onComplete}) async {
    if (onComplete != null) {
      _flutterTts.setCompletionHandler(onComplete);
    }
    await _flutterTts.speak(text);
  }

  Future<void> stopSpeaking() async {
    await _flutterTts.stop();
  }
}
