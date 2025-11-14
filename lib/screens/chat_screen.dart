import 'dart:async';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:avatar_glow/avatar_glow.dart'; // mic glow effect
import 'package:speech_to_text/speech_to_text.dart'
    as stt; // for testing before Whisper

class ChatScreen extends StatefulWidget {
  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<Map<String, String>> _messages = [];
  final TextEditingController _controller = TextEditingController();

  Interpreter? _whisperInterpreter;
  bool _isListening = false;
  late stt.SpeechToText _speech;

  String _liveText = ""; // 🔹 show partial transcription

  @override
  void initState() {
    super.initState();
    _loadModel();
    _speech = stt.SpeechToText(); // replace later with Whisper inference
  }

  Future<void> _loadModel() async {
    try {
      _whisperInterpreter = await Interpreter.fromAsset(
        'assets/models/whisper-base-transcribe-translate.tflite',
      );
      print("✅ Whisper Base TFLite loaded");
    } catch (e) {
      print("❌ Failed to load Whisper model: $e");
    }
  }

  void _sendMessage(String text) {
    if (text.trim().isEmpty) return;

    setState(() {
      _messages.add({"sender": "user", "text": text});
      _liveText = "";
    });
  }

  /// 🔹 Voice input using Whisper (dummy with SpeechToText for now)

  Future<void> _startListening() async {
    var status = await Permission.microphone.request();
    if (status.isDenied || status.isPermanentlyDenied) {
      print("❌ Microphone permission denied");
      return;
    }

    bool available = await _speech.initialize();
    if (available) {
      setState(() {
        _isListening = true;
        _liveText = "";
      });

      _speech.listen(
        onResult: (val) {
          setState(() {
            _liveText = val.recognizedWords;
          });
          if (val.finalResult) {
            _sendMessage(val.recognizedWords);
            _isListening = false;
          }
        },
      );
    }
  }

  void _stopListening() {
    _speech.stop();
    setState(() {
      _isListening = false;
      if (_liveText.isNotEmpty) {
        _sendMessage(_liveText);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(),
        ),
        title: Text(
          "Imrabo",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        actions: [IconButton(onPressed: () {}, icon: Icon(Icons.settings))],
      ),
      body: Column(
        children: [
          SizedBox(height: 10),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.amber,
                borderRadius: BorderRadius.circular(25),
              ),
              child: ListView.builder(
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final msg = _messages[index];
                  return Align(
                    alignment: msg["sender"] == "user"
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      margin: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.blueAccent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        msg["text"]!,
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          SizedBox(height: 10),

          // 🔹 Live transcription preview while speaking
          if (_liveText.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                "🎙 $_liveText",
                style: TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
              ),
            ),

          // 🔹 Listening mic with glow animation
          AvatarGlow(
            animate: _isListening,
            glowColor: Colors.indigo,
            glowRadiusFactor: 60.0,
            duration: Duration(milliseconds: 2000),
            startDelay: Duration(milliseconds: 100),
            repeat: true,
            child: FloatingActionButton(
              onPressed: _isListening ? _stopListening : _startListening,
              child: Icon(_isListening ? Icons.mic : Icons.mic_none),
            ),
          ),

          SizedBox(height: 20),
        ],
      ),
    );
  }
}
