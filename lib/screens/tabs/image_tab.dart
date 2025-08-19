import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import '../../services/api_service.dart';
import '../../services/translation_result.dart';
import '../translation_screen.dart';

typedef TranslateCallbackSetter =
    void Function(VoidCallback? callback, bool canTranslate);

class ImageTab extends StatefulWidget {
  final String selectedLanguage;
  final TranslateCallbackSetter onTranslateCallbackChanged;

  const ImageTab({
    super.key,
    required this.selectedLanguage,
    required this.onTranslateCallbackChanged,
  });

  @override
  ImageTabState createState() => ImageTabState();
}

class ImageTabState extends State<ImageTab> {
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  bool _isLoading = false;
  String? _translationResult;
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
    bool canTranslate = _selectedImage != null && !_isLoading;
    widget.onTranslateCallbackChanged(
      canTranslate ? _translateImage : null,
      canTranslate,
    );
  }

  Future<void> _pickImage() async {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Gallery'),
                onTap: () {
                  Navigator.of(context).pop();
                  _getImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Camera'),
                onTap: () {
                  Navigator.of(context).pop();
                  _getImage(ImageSource.camera);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _getImage(ImageSource source) async {
    final XFile? image = await _picker.pickImage(source: source);
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
        _translationResult = null;
        _audioPath = null;
        _originalText = null;
      });
      _updateCallback();
    }
  }

  Future<void> _translateImage() async {
    if (_selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select an image first")),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _translationResult = null;
      _audioPath = null;
    });
    _updateCallback();

    try {
      // Use the /translate endpoint for file uploads
      final result = await ApiService.translateFile(
        file: _selectedImage!,
        targetLanguage: widget.selectedLanguage,
      );

      final translationResult = TranslationResult.fromJson(result);

      setState(() {
        _translationResult = translationResult.translation;
        _originalText =
            translationResult.originalText ?? 'Extracted text from image';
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
                  originalText: _originalText ?? 'Extracted text from image',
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
        ).showSnackBar(SnackBar(content: Text("Translation failed: $e")));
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
          // Image upload area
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
                  _selectedImage == null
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
                              'Upload your image',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'JPG, PNG up to 10MB',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade500,
                              ),
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton(
                              onPressed: _pickImage,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.grey.shade200,
                                foregroundColor: Colors.black87,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 32,
                                  vertical: 12,
                                ),
                              ),
                              child: const Text('Open Camera / Gallery'),
                            ),
                          ],
                        ),
                      )
                      : Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            // Image preview
                            Expanded(
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey.withOpacity(0.3),
                                      spreadRadius: 1,
                                      blurRadius: 5,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.file(
                                    _selectedImage!,
                                    fit: BoxFit.contain,
                                    width: double.infinity,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Change image button
                            ElevatedButton(
                              onPressed: _pickImage,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.grey.shade200,
                                foregroundColor: Colors.black87,
                                elevation: 0,
                              ),
                              child: const Text('Change Image'),
                            ),

                            // Loading indicator
                            if (_isLoading) ...[
                              const SizedBox(height: 16),
                              const Center(
                                child: Column(
                                  children: [
                                    CircularProgressIndicator(
                                      color: Color(0xFF6366F1),
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      'Extracting and translating text from image...',
                                    ),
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
