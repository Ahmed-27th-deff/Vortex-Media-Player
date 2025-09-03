// lib/widgets/app_drawer.dart
import 'package:flutter/material.dart';
import '../constants.dart';

const _kBrowseRoute = '/browse';
const _kFavoritesRoute = '/favorites';
const _kSettingsRoute = '/settings';

class AppDrawer extends StatelessWidget {
  const AppDrawer({Key? key}) : super(key: key);

  void _closeAndNavigate(BuildContext context, String route) {
    Navigator.pop(context); // close drawer
    Navigator.pushNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(padding: EdgeInsets.zero, children: [
        const DrawerHeader(
          decoration: BoxDecoration(color: AppColors.borderGray),
          child: Text(
            'Vortex',
            style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
          ),
        ),
        // ------------------ Browse (main view) ------------------
        ListTile(
          leading: const Icon(Icons.explore_rounded),
          title: const Text('Browse'),
          onTap: () => _closeAndNavigate(context, _kBrowseRoute),
        ),
        // ------------------ Favorites ------------------
        ListTile(
          leading: const Icon(Icons.star, color: Colors.yellow),
          title: const Text('Favorites'),
          onTap: () => _closeAndNavigate(context, _kFavoritesRoute),
        ),
        // ------------------ Settings ------------------
        ListTile(
          leading: const Icon(Icons.settings_rounded),
          title: const Text('Settings'),
          onTap: () => _closeAndNavigate(context, _kSettingsRoute),
        ),
      ]),
    );
  }
}
