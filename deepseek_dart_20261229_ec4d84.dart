import 'package:audio_service/audio_service.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TtsAudioHandler extends BaseAudioHandler with QueueHandler, SeekHandler {
  final FlutterTts _tts = FlutterTts();
  String _currentText = '';
  bool _isPaused = false;

  TtsAudioHandler() {
    _tts.setLanguage('en-US');
    _tts.setSpeechRate(0.5);
    _tts.awaitSpeakCompletion(true);

    _tts.setCompletionHandler(() {
      playbackState.add(playbackState.value.copyWith(
        processingState: AudioProcessingState.completed,
        playing: false,
      ));
    });

    _tts.setPauseHandler((_) {
      playbackState.add(playbackState.value.copyWith(
        processingState: AudioProcessingState.ready,
        playing: false,
      ));
    });
  }

  Future<void> loadText(String text) async {
    _currentText = text;
    _isPaused = false;
  }

  @override
  Future<void> play() async {
    if (_currentText.isEmpty) return;
    playbackState.add(playbackState.value.copyWith(
      processingState: AudioProcessingState.ready,
      playing: true,
    ));
    await _tts.speak(_currentText);
  }

  @override
  Future<void> pause() async {
    await _tts.pause();
    _isPaused = true;
    playbackState.add(playbackState.value.copyWith(playing: false));
  }

  @override
  Future<void> stop() async {
    await _tts.stop();
    _isPaused = false;
    playbackState.add(playbackState.value.copyWith(
      processingState: AudioProcessingState.idle,
      playing: false,
    ));
    await super.stop();
  }
}