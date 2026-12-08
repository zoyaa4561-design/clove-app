import 'package:flutter/material.dart';
import 'theme/clove_theme.dart';
import 'state/clove_store.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const CloveApp());
}

class CloveApp extends StatefulWidget {
  const CloveApp({super.key});

  @override
  State<CloveApp> createState() => _CloveAppState();
}

class _CloveAppState extends State<CloveApp> {
  final CloveStore _store = CloveStore();

  @override
  void initState() {
    super.initState();
    _store.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return CloveStoreScope(
      store: _store,
      child: MaterialApp(
        title: 'CLOVE',
        debugShowCheckedModeBanner: false,
        theme: CloveTheme.light,
        home: const SplashScreen(),
      ),
    );
  }
}
