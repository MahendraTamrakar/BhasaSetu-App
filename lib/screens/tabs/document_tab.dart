import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:io';
import '../../services/api_service.dart';
import '../../services/translation_result.dart';
import '../translation_screen.dart';

typedef TranslateCallbackSetter =
    void Function(VoidCallback? callback, bool canTranslate);

class DocumentTab extends StatefulWidget {
  final String selectedLanguage;
  final TranslateCallbackSetter onTranslateCallbackChanged;

  const DocumentTab({
    Key? key,
    required this.selectedLanguage,
    required this.onTranslateCallbackChanged,
  }) : super(key: key);

  @override
  DocumentTabState createState() => DocumentTabState();
}

class DocumentTabState extends State<DocumentTab> {
  File? _selectedDocument;
  bool _isLoading = false;
  String? _translatedText;
  String? _audioPath;
  final AudioPlayer _audioPlayer = AudioPlayer();
  String? _originalText;

  @override
  void initState() {
    super.initState();
    _updateCallback();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  void _updateCallback() {
    bool canTranslate = _selectedDocument != null && !_isLoading;
    widget.onTranslateCallbackChanged(
      canTranslate ? _translateDocument : null,
      canTranslate,
    );
  }

  Future<void> _pickDocument() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx'],
    );

    if (result != null) {
      setState(() {
        _selectedDocument = File(result.files.single.path!);
        _translatedText = null; // Clear previous translation
        _audioPath = null;
        _originalText = null;
      });
      _updateCallback();
    }
  }

  Future<void> _translateDocument() async {
    if (_selectedDocument == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a document first')),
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
      // Use the /translate endpoint for file uploads
      final result = await ApiService.translateFile(
        file: _selectedDocument!,
        targetLanguage: widget.selectedLanguage,
      );

      final translationResult = TranslationResult.fromJson(result);

      setState(() {
        _translatedText = translationResult.translation;
        _originalText = translationResult.originalText ?? 'Document content';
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
                  originalText: _originalText ?? 'Document content',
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
      final audioFile = File('${tempDir.path}/$audioFilename');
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
          // Document upload area
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: Colors.grey.shade300,
                  style: BorderStyle.solid,
                ),
                borderRadius: BorderRadius.circular(8.0),
              ),
              child:
                  _selectedDocument == null
                      ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.cloud_upload_outlined,
                              size: 64,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'PDF, DOCX up to 10MB',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade500,
                              ),
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton(
                              onPressed: _pickDocument,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.grey.shade200,
                                foregroundColor: Colors.black87,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 32,
                                  vertical: 12,
                                ),
                              ),
                              child: const Text('Browse Files'),
                            ),
                          ],
                        ),
                      )
                      : Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Document info
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.description,
                                    color: Colors.blue,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _selectedDocument!.path
                                              .split('/')
                                              .last,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Ready to translate',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: _pickDocument,
                                    child: const Text('Change'),
                                  ),
                                ],
                              ),
                            ),

                            // Loading indicator
                            if (_isLoading) ...[
                              const SizedBox(height: 20),
                              const Center(
                                child: Column(
                                  children: [
                                    CircularProgressIndicator(
                                      color: Color(0xFF6366F1),
                                    ),
                                    SizedBox(height: 8),
                                    Text('Translating document...'),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
            ),
          ),
        ],
      ),
    );
  }
}
