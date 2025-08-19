import 'package:flutter/material.dart';
import 'dart:io';
import 'package:path/path.dart' as path;
import 'package:audioplayers/audioplayers.dart';
import '../../services/api_service.dart';
import '../../services/translation_result.dart';
import '../translation_screen.dart';

typedef TranslateCallbackSetter =
    void Function(VoidCallback? callback, bool canTranslate);

class TextTab extends StatefulWidget {
  final String selectedLanguage;
  final TranslateCallbackSetter onTranslateCallbackChanged;

  const TextTab({
    super.key,
    required this.selectedLanguage,
    required this.onTranslateCallbackChanged,
  });

  @override
  TextTabState createState() => TextTabState();
}

class TextTabState extends State<TextTab> {
  final TextEditingController _textController = TextEditingController();
  bool _isLoading = false;
  String? _translatedText;
  String? _audioPath;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _updateCallback();
    _textController.addListener(_updateCallback);
  }

  @override
  void dispose() {
    _textController.removeListener(_updateCallback);
    _textController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _updateCallback() {
    bool canTranslate = _textController.text.trim().isNotEmpty && !_isLoading;
    widget.onTranslateCallbackChanged(
      canTranslate ? _translateText : null,
      canTranslate,
    );
  }

  Future<void> _translateText() async {
    if (_textController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter some text to translate')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _translatedText = null;
      _audioPath = null;
    });
    _updateCallback();

    try {
      // Call text translation API using the /translate-text endpoint
      final result = await ApiService.translateText(
        text: _textController.text,
        targetLanguage: widget.selectedLanguage,
      );

      final translationResult = TranslationResult.fromJson(result);

      setState(() {
        _translatedText = translationResult.translation;
      });

      // Download audio if available
      String? audioPath;
      if (translationResult.audioFile != null) {
        audioPath = await _downloadAndSaveAudio(translationResult.audioFile!);
      }

      // Navigate to translation result page
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (context) => TranslationScreen(
                  originalText: _textController.text,
                  translatedText: translationResult.translation,
                  targetLanguage: widget.selectedLanguage,
                  audioPath: audioPath,
                ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Translation failed: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        _updateCallback();
      }
    }
  }

  Future<String?> _downloadAndSaveAudio(String audioFilename) async {
    try {
      final audioBytes = await ApiService.downloadAudio(audioFilename);
      final tempDir = Directory.systemTemp;
      final audioFile = File(path.join(tempDir.path, audioFilename));
      await audioFile.writeAsBytes(audioBytes);
      return audioFile.path;
    } catch (e) {
      print('Failed to download audio: $e');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Input text area
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: TextField(
                controller: _textController,
                maxLines: null,
                expands: true,
                decoration: const InputDecoration(
                  hintText: 'Enter English text here...',
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(16.0),
                ),
                onChanged: (value) {
                  // Clear previous translation when text changes
                  if (_translatedText != null) {
                    setState(() {
                      _translatedText = null;
                      _audioPath = null;
                    });
                  }
                },
              ),
            ),
          ),

          // Loading indicator
          if (_isLoading) ...[
            const SizedBox(height: 16),
            const Center(
              child: Column(
                children: [
                  CircularProgressIndicator(color: Color(0xFF6366F1)),
                  SizedBox(height: 8),
                  Text('Translating...'),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
