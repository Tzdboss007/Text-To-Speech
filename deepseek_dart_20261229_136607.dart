import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:extract_text/extract_text.dart';
import 'package:file_picker/file_picker.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) =>
      MaterialApp(home: ReaderScreen());
}

class ReaderScreen extends StatefulWidget {
  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  final FlutterTts _tts = FlutterTts();
  final TextEditingController _textCtrl = TextEditingController();
  bool _isPlaying = false;
  bool _isPaused = false;

  @override
  void initState() {
    super.initState();
    _tts.setLanguage("en-US");
    _tts.setSpeechRate(0.5);
    _tts.awaitSpeakCompletion(true);
  }

  Future<void> _pickAndExtract() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'docx', 'txt'],
    );
    if (result == null) return;
    final path = result.files.single.path!;
    final text = await ExtractText.fromFile(path);
    setState(() => _textCtrl.text = text);
  }

  Future<void> _play() async {
    if (_isPaused) {
      _isPaused = false;
      _isPlaying = true;
      await _tts.speak(_textCtrl.text); // resume from start if engine doesn't support resume
    } else {
      _isPlaying = true;
      await _tts.speak(_textCtrl.text);
    }
    setState(() => _isPlaying = false);
  }

  Future<void> _pause() async {
    await _tts.pause();
    setState(() { _isPaused = true; _isPlaying = false; });
  }

  Future<void> _stop() async {
    await _tts.stop();
    setState(() { _isPlaying = false; _isPaused = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("TTS Reader")),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          ElevatedButton.icon(
            onPressed: _pickAndExtract,
            icon: const Icon(Icons.upload_file),
            label: const Text("Upload PDF / DOCX / TXT"),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: TextField(
              controller: _textCtrl,
              maxLines: null,
              expands: true,
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),
          ),
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            IconButton(
              iconSize: 40,
              icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
              onPressed: _isPlaying ? _pause : _play,
            ),
            IconButton(
              iconSize: 40,
              icon: const Icon(Icons.stop),
              onPressed: _stop,
            ),
          ]),
        ]),
      ),
    );
  }
}