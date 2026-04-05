import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:cardmon/providers/collection_provider.dart';
import 'package:cardmon/screens/main_shell.dart';

void main() {
  runApp(const CardMonApp());
}

class CardMonApp extends StatelessWidget {
  const CardMonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<CollectionProvider>(
      create: (_) => CollectionProvider()..loadCollection(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'CardMon',
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: const Color(0xFFE53935),
          scaffoldBackgroundColor: const Color(0xFFFFF8E7),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFFE53935),
            foregroundColor: Colors.white,
            centerTitle: true,
          ),
        ),
        home: const MainShell(),
      ),
    );
  }
}