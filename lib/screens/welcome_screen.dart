import 'package:flutter/material.dart';
import '../utils/different_hello.dart';
import '../utils/routes.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 251, 242, 242),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 18.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Column(
                children: [
                  //const SizedBox(height: 16),
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'Bhasha',
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            foreground:
                                Paint()
                                  ..shader = LinearGradient(
                                    colors: [
                                      const Color.fromARGB(255, 7, 147, 12),
                                      const Color.fromARGB(255, 148, 233, 122),
                                    ],
                                  ).createShader(
                                    const Rect.fromLTWH(
                                      0.0,
                                      50.0,
                                      200.0,
                                      100.0,
                                    ),
                                  ),
                          ),
                        ),
                        TextSpan(
                          text: 'Setu',
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            foreground:
                                Paint()
                                  ..shader = LinearGradient(
                                    colors: [
                                      const Color.fromARGB(255, 241, 125, 30),
                                      const Color.fromARGB(255, 237, 122, 22),
                                    ],
                                  ).createShader(
                                    const Rect.fromLTWH(
                                      50.0,
                                      50.0,
                                      200.0,
                                      70.0,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28.0),
                    child: const Text(
                      "Easily translate PDFs, Word documents, and even text from images into your native language.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        color: Color.fromARGB(255, 77, 76, 76),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 35),
                  const HelloLanguages(),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 44.0),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black87,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 80,
                          vertical: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),

                      onPressed: () {
                        Navigator.of(context).pushNamed(homePageRoute);
                      },
                      child: const Text(
                        "Get Started",
                        style: TextStyle(
                          color: Color.fromARGB(255, 224, 223, 223),
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Image.asset(
                        'assets/images/hello5.png',
                        width: 330,
                        height: 410,
                        alignment: Alignment(0, 2),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
