import 'package:flutter/material.dart';
import '../theme/clove_theme.dart';
import 'auth_screen.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CloveColors.ivory,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: CloveColors.softBeige,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.checkroom_rounded, size: 112, color: CloveColors.forestGreen),
                      SizedBox(height: 16),
                      Text(
                        'Koleksi Signature 2026',
                        style: TextStyle(
                          color: CloveColors.forestGreen,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'CLOVE.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: CloveColors.charcoal,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Your Style, Your Story',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  fontStyle: FontStyle.italic,
                  color: CloveColors.forestGreen,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Fashion terbaik, dalam satu aplikasi. Temukan pilihan busana pria dan wanita yang nyaman dan elegan.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54, height: 1.5),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const AuthScreen()),
                  );
                },
                child: const Text('Mulai Sekarang ->'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
