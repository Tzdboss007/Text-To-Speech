import 'package:flutter/material.dart';
import 'package:extract_text/extract_text.dart';
import 'package:file_picker/file_picker.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:audio_service/audio_service.dart';
import 'audio_handler.dart';

late TtsAudioHandler _audioHandler;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _audioHandler = await AudioService.init(
    builder: () => TtsAudioHandler(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.example.tts.channel',
      androidNotificationChannelName: 'TTS Playback',
      androidNotificationOngoing: true,
    ),
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) =>
      const MaterialApp(home: ReaderScreen());
}

class ReaderScreen extends StatefulWidget {
  const ReaderScreen({super.key});
  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  final TextEditingController _textCtrl = TextEditingController();
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isPlaying = false;
  bool _isListening = false;

  Future<void> _pickAndExtract() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'docx', 'txt'],
    );
    if (result == null) return;
    final path = result.files.single.path!;
    try {
      final text = await ExtractText.fromFile(path);
      setState(() => _textCtrl.text = text);
      await _audioHandler.loadText(text);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to extract text: $e')),
        );
      }
    }
  }

  Future<void> _togglePlay() async {
    if (_isPlaying) {
      await _audioHandler.pause();
      setState(() => _isPlaying = false);
    } else {
      await _audioHandler.loadText(_textCtrl.text);
      await _audioHandler.play();
      setState(() => _isPlaying = true);
    }
  }

  Future<void> _startListening() async {
    final available = await _speech.initialize();
    if (!available) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Speech recognition not available')),
        );
      }
      return;
    }
    await _speech.listen(
      onResult: (result) {
        setState(() => _textCtrl.text = result.recognizedWords);
      },
    );
    setState(() => _isListening = true);
  }

  Future<void> _stopListening() async {
    await _speech.stop();
    setState(() => _isListening = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('TTS Reader')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          Row(children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _pickAndExtract,
                icon: const Icon(Icons.upload_file),
                label: const Text('Upload PDF / DOCX / TXT'),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: _isListening ? _stopListening : _startListening,
              icon: Icon(_isListening ? Icons.mic_off : Icons.mic),
              tooltip: 'Voice to Text',
            ),
          ]),
          const SizedBox(height: 8),
          Expanded(
            child: TextField(
              controller: _textCtrl,
              maxLines: null,
              expands: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Text will appear here after uploading a document...',
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            IconButton(
              iconSize: 48,
              icon: Icon(_isPlaying ? Icons.pause_circle : Icons.play_circle),
              onPressed: _togglePlay,
            ),
            IconButton(
              iconSize: 48,
              icon: const Icon(Icons.stop_circle),
              onPressed: () async {
                await _audioHandler.stop();
                setState(() => _isPlaying = false);
              },
            ),
          ]),
        ]),
      ),
    );
  }
}