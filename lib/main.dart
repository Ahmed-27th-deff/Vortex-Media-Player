// lib/main.dart
import 'package:flutter/material.dart';
import 'package:vortex/constants.dart';
import 'package:vortex/views/browse_view.dart';
import 'package:vortex/views/favorites_view.dart';
import 'package:vortex/views/settings_view.dart'; // <-- create if you have it

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vortex',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        fontFamily: kFont,
      ),
      initialRoute: '/browse',
      routes: {
        '/browse': (_) => const BrowseView(),
        '/favorites': (_) => const FavoritesView(),
        '/settings': (_) => const SettingsView(), // your settings page
      },
    );
  }
}
