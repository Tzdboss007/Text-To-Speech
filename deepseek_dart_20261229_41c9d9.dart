final speech = SpeechToText();
await speech.initialize();
await speech.listen(onResult: (r) => setState(() => _textCtrl.text = r.recognizedWords));
await speech.stop();