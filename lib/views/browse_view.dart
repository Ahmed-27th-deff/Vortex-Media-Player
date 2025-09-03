// lib/views/browse_view.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:vortex/utils/favorites_manager.dart';
import 'package:vortex/utils/permissions.dart';
import 'package:vortex/widgets/add_directory_button.dart';
import 'package:vortex/widgets/app_drawer.dart';
import 'directory_content_view.dart';

class BrowseView extends StatefulWidget {
  const BrowseView({Key? key}) : super(key: key);
  @override
  State<BrowseView> createState() => _BrowseViewState();
}

class _BrowseViewState extends State<BrowseView> {
  final List<Directory> _selectedRoots = [];

  bool _permissionsGranted = false;
  bool _checkingPermissions = true;

  @override
  void initState() {
    super.initState();
    _initPermissions();
  }

  Future<void> _initPermissions() async {
    final granted = await requestAllStoragePermissions();
    setState(() {
      _permissionsGranted = granted;
      _checkingPermissions = false;
    });
    if (!granted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Storage permission not granted – read‑only mode.')),
      );
    }
  }

  void _onDirectoryPicked(Directory dir) {
    if (_selectedRoots.any((d) => d.path == dir.path)) return;
    setState(() => _selectedRoots.add(dir));
  }

  // ---------- favourite helpers (same as before) ----------
  Future<bool> _isFavourite(String path) => FavoritesManager.isFavourite(path);
  Future<void> _toggleFavourite(String path) async {
    await FavoritesManager.toggle(path);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // -------------------- Drawer --------------------
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Browse Storage'),
        centerTitle: true,
        actions: [
          AddDirectoryButton(onDirectoryPicked: _onDirectoryPicked),
        ],
      ),
      // -------------------- Body --------------------
      body: _checkingPermissions
          ? const Center(child: CircularProgressIndicator())
          : _selectedRoots.isEmpty
          ? const Center(
        child: Text(
          'Start add directories to browse',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          textAlign: TextAlign.center,
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _selectedRoots.length,
        itemBuilder: (context, i) {
          final Directory root = _selectedRoots[i];
          final String name = root.path.split('/').last;
          return Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 4,
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: ListTile(
              leading: const Icon(Icons.folder, color: Colors.amber),
              title: Text(name,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                // -------- favourite star ----------
                FutureBuilder<bool>(
                  future: _isFavourite(root.path),
                  builder: (_, snap) {
                    final bool fav = snap.data ?? false;
                    return IconButton(
                      tooltip:
                      fav ? 'Remove from favourites' : 'Add to favourites',
                      icon: Icon(
                        fav ? Icons.star : Icons.star_border,
                        color: fav ? Colors.yellow[700] : null,
                      ),
                      onPressed: () => _toggleFavourite(root.path),
                    );
                  },
                ),
                const Icon(Icons.chevron_right),
              ]),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => DirectoryContentView(rootDirectory: root),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
