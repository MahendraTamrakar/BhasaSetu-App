import 'package:bhasa_setu/screens/ai_summary_screen.dart';
import 'package:bhasa_setu/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'screens/translation_screen.dart';
import 'screens/welcome_screen.dart';
import 'utils/routes.dart';

void main() {
  runApp(BhasaSetu());
}

class BhasaSetu extends StatelessWidget {
  const BhasaSetu({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "BhasaSetu",
      debugShowCheckedModeBanner: false,
      initialRoute: welcomePageRoute,
      routes: {
        welcomePageRoute: (context) => const WelcomePage(),
        homePageRoute: (context) => const HomeScreen(),
        translationPageRoute:
            (context) => const TranslationScreen(
              originalText: '',
              translatedText: '',
              targetLanguage: '',
            ),
        summaryPageRoute:
            (context) => const AISummaryPage(
              originalText: '',
              translatedText: '',
              targetLanguage: '',
            ),
      },
    );
  }
}
