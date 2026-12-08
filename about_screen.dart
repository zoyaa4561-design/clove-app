import 'package:flutter/material.dart';
import '../state/clove_store.dart';
import '../theme/clove_theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = CloveStoreScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Tentang CLOVE')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Column(
              children: [
                const Icon(Icons.eco_rounded, size: 42, color: CloveColors.forestGreen),
                Text(store.storeName, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
                Text(store.tagline, style: const TextStyle(fontStyle: FontStyle.italic, color: CloveColors.forestGreen)),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(store.aboutIntro, style: const TextStyle(height: 1.5)),
          const SizedBox(height: 20),
          const Text('Visi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: CloveColors.forestGreen)),
          const SizedBox(height: 6),
          Text(store.vision, style: const TextStyle(height: 1.5)),
          const SizedBox(height: 20),
          const Text('Misi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: CloveColors.forestGreen)),
          const SizedBox(height: 6),
          for (int i = 0; i < store.missions.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text('${i + 1}. ${store.missions[i]}'),
            ),
          const SizedBox(height: 16),
          Card(
            color: CloveColors.cardCream,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Kontak & Operasional', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text('Jam Operasional: ${store.operationalHours}', style: const TextStyle(fontSize: 13)),
                  Text('Kontak: ${store.contactPhone}', style: const TextStyle(fontSize: 13)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text('CLOVE — Express Your Style, Be Yourself.',
              textAlign: TextAlign.center,
              style: TextStyle(fontStyle: FontStyle.italic, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
