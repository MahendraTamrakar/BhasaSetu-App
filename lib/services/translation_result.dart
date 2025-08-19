class TranslationResult {
  final String translation;
  final String? audioFile;
  final String?
  originalText; // Add this field if your API returns the original text

  TranslationResult({
    required this.translation,
    this.audioFile,
    this.originalText,
  });

  factory TranslationResult.fromJson(Map<String, dynamic> json) {
    return TranslationResult(
      translation: json['translated_text'] ?? json['translation'] ?? '',
      audioFile: json['audioFile'],
      originalText: json['originalText'], // Add this if your API provides it
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'translation': translation,
      'audioFile': audioFile,
      'originalText': originalText,
    };
  }
}
