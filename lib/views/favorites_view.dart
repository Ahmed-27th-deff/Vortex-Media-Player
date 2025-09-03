// lib/views/favorites_view.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:vortex/utils/favorites_manager.dart';
import 'package:vortex/views/directory_content_view.dart';


class FavoritesView extends StatefulWidget {
  const FavoritesView({Key? key}) : super(key: key);
  @override
  State<FavoritesView> createState() => _FavoritesViewState();
}

class _FavoritesViewState extends State<FavoritesView> {
  Set<String> _favPaths = {};

  @override
  void initState() {
    super.initState();
    _loadFavourites();
  }

  Future<void> _loadFavourites() async {
    final Set<String> fav = await FavoritesManager.getAll();
    setState(() => _favPaths = fav);
  }

  // -----------------------------------------------------------------
  // Helper to turn an arbitrary path into a proper File/Directory
  // -----------------------------------------------------------------
  FileSystemEntity? _entityFromPath(String path) {
    final file = File(path);
    if (file.existsSync()) return file;
    final dir = Directory(path);
    if (dir.existsSync()) return dir;
    return null; // path no longer exists
  }

  @override
  Widget build(BuildContext context) {
    if (_favPaths.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Favorites'),
          centerTitle: true,
        ),
        body: const Center(child: Text('No favourites yet.')),
      );
    }

    // Build a list of existing entities – if the file/folder was removed we simply skip it.
    final List<FileSystemEntity> existing = _favPaths
        .map(_entityFromPath)
        .whereType<FileSystemEntity>()
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: existing.length,
        itemBuilder: (context, i) {
          final entity = existing[i];
          final String name = entity.path.split('/').last;
          final bool isDir = entity is Directory;

          // The card looks exactly like the ones used in the Browse view.
          return Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 3,
            margin: const EdgeInsets.symmetric(vertical: 6),
            child: ListTile(
              leading: Icon(isDir ? Icons.folder : Icons.insert_drive_file,
                  color: isDir ? Colors.amber : null),
              title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
              trailing: const Icon(Icons.star, color: Colors.yellow), // always filled because we are in favourites
              onTap: () {
                // Open the same DirectoryTree view – if it is a folder we push the whole tree,
                // if it is a file we could just show a preview – for simplicity we open a tree page.
                if (entity is Directory) {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => DirectoryContentView(rootDirectory: entity),
                    ),
                  );
                } else {
                  // For a file we just show a simple SnackBar (you could open it with a viewer)
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('File: $name')),
                  );
                }
              },
            ),
          );
        },
      ),
    );
  }
}
