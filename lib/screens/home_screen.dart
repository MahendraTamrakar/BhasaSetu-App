import 'package:flutter/material.dart';
import 'tabs/text_tab.dart';
import 'tabs/document_tab.dart';
import 'tabs/image_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedLanguage = 'Hindi';

  // Callback functions for each tab
  VoidCallback? _textTranslateCallback;
  VoidCallback? _documentTranslateCallback;
  VoidCallback? _imageTranslateCallback;

  // Can translate flags for each tab
  bool _canTranslateText = false;
  bool _canTranslateDocument = false;
  bool _canTranslateImage = false;

  // Map display names to API names
  final Map<String, String> _languageMap = {
    'Hindi (हिंदी)': 'Hindi',
    'English': 'English',
    'Bengali (বাংলা)': 'Bengali',
    'Tamil (தமிழ்)': 'Tamil',
    'Telugu (తెలుగు)': 'Telugu',
    'Marathi (मराठी)': 'Marathi',
    'Gujarati (ગુજરાતી)': 'Gujarati',
    'Kannada (ಕನ್ನಡ)': 'Kannada',
    'Malayalam (മലയാളം)': 'Malayalam',
    'Punjabi (ਪੰਜਾਬੀ)': 'Punjabi',
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _onLanguageChanged(String newLanguage) {
    setState(() {
      _selectedLanguage = _languageMap[newLanguage] ?? 'Hindi';
    });
  }

  // Callback setters for tabs to register their translate functions
  // Fixed: Use WidgetsBinding.instance.addPostFrameCallback to defer setState
  void _setTextTranslateCallback(VoidCallback? callback, bool canTranslate) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          _textTranslateCallback = callback;
          _canTranslateText = canTranslate;
        });
      }
    });
  }

  void _setDocumentTranslateCallback(
    VoidCallback? callback,
    bool canTranslate,
  ) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          _documentTranslateCallback = callback;
          _canTranslateDocument = canTranslate;
        });
      }
    });
  }

  void _setImageTranslateCallback(VoidCallback? callback, bool canTranslate) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          _imageTranslateCallback = callback;
          _canTranslateImage = canTranslate;
        });
      }
    });
  }

  void _onTranslate() {
    // Handle translation based on current tab
    int currentIndex = _tabController.index;

    switch (currentIndex) {
      case 0:
        _textTranslateCallback?.call();
        break;
      case 1:
        _documentTranslateCallback?.call();
        break;
      case 2:
        _imageTranslateCallback?.call();
        break;
    }
  }

  bool _canTranslate() {
    int currentIndex = _tabController.index;

    switch (currentIndex) {
      case 0:
        return _canTranslateText;
      case 1:
        return _canTranslateDocument;
      case 2:
        return _canTranslateImage;
      default:
        return false;
    }
  }

  Widget _buildLanguageSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _languageMap.keys.firstWhere(
            (key) => _languageMap[key] == _selectedLanguage,
            orElse: () => 'Hindi (हिंदी)',
          ),
          icon: const Icon(Icons.keyboard_arrow_down),
          isExpanded: true,
          items:
              _languageMap.keys.map((String displayName) {
                return DropdownMenuItem<String>(
                  value: displayName,
                  child: Text(
                    displayName,
                    style: const TextStyle(fontSize: 14),
                  ),
                );
              }).toList(),
          onChanged: (String? newValue) {
            if (newValue != null) {
              _onLanguageChanged(newValue);
            }
          },
        ),
      ),
    );
  }

  Widget _buildTranslateButton() {
    return AnimatedBuilder(
      animation: _tabController,
      builder: (context, child) {
        bool canTranslate = _canTranslate();

        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: canTranslate ? _onTranslate : null,
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  canTranslate ? const Color(0xFF6366F1) : Colors.grey.shade300,
              foregroundColor:
                  canTranslate ? Colors.white : Colors.grey.shade600,
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: canTranslate ? 2 : 0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.translate,
                  size: 20,
                  color: canTranslate ? Colors.white : Colors.grey.shade600,
                ),
                const SizedBox(width: 8),
                Text(
                  'Translate',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: canTranslate ? Colors.white : Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _getTabHintText() {
    switch (_tabController.index) {
      case 0:
        return 'Enter text to translate';
      case 1:
        return 'Select a document to translate';
      case 2:
        return 'Select an image to translate';
      default:
        return 'Ready to translate';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        elevation: 0,
        title: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'Bhasha',
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                        foreground:
                            Paint()
                              ..shader = const LinearGradient(
                                colors: [
                                  Color.fromARGB(255, 7, 147, 12),
                                  Color.fromARGB(255, 148, 233, 122),
                                ],
                              ).createShader(
                                const Rect.fromLTWH(0.0, 50.0, 200.0, 100.0),
                              ),
                      ),
                    ),
                    TextSpan(
                      text: 'Setu',
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                        foreground:
                            Paint()
                              ..shader = const LinearGradient(
                                colors: [
                                  Color.fromARGB(255, 241, 125, 30),
                                  Color.fromARGB(255, 237, 122, 22),
                                ],
                              ).createShader(
                                const Rect.fromLTWH(50.0, 50.0, 200.0, 70.0),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                'Your personal translator',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 12,
                  fontWeight: FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              labelColor: const Color(0xFF6366F1),
              unselectedLabelColor: Colors.grey.shade600,
              indicatorColor: const Color(0xFF6366F1),
              indicatorWeight: 2,
              tabs: const [
                Tab(text: 'Text'),
                Tab(text: 'Document'),
                Tab(text: 'Image'),
              ],
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      TextTab(
                        selectedLanguage: _selectedLanguage,
                        onTranslateCallbackChanged: _setTextTranslateCallback,
                      ),
                      DocumentTab(
                        selectedLanguage: _selectedLanguage,
                        onTranslateCallbackChanged:
                            _setDocumentTranslateCallback,
                      ),
                      ImageTab(
                        selectedLanguage: _selectedLanguage,
                        onTranslateCallbackChanged: _setImageTranslateCallback,
                      ),
                    ],
                  ),
                ),
                // Fixed translation controls at the bottom
                Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.shade300,
                        blurRadius: 4,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'Translate to:',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.black87,
                              ),
                            ),
                            const Spacer(),
                            AnimatedBuilder(
                              animation: _tabController,
                              builder: (context, child) {
                                return Text(
                                  _getTabHintText(),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                    fontStyle: FontStyle.italic,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _buildLanguageSelector(),
                        const SizedBox(height: 16),
                        _buildTranslateButton(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
