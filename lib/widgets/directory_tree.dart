// lib/widgets/directory_tree.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:vortex/utils/favorites_manager.dart';
import 'package:vortex/utils/settings_manager.dart';
import 'package:vortex/views/directory_content_view.dart';


class DirectoryTree extends StatefulWidget {
  final Directory root;
  const DirectoryTree({Key? key, required this.root}) : super(key: key);

  @override
  State<DirectoryTree> createState() => _DirectoryTreeState();
}

class _DirectoryTreeState extends State<DirectoryTree> {
  // -----------------------------------------------------------------
  // CRUD helpers (create / rename / delete)
  // -----------------------------------------------------------------
  Future<void> _createFolder(Directory parent) async {
    final TextEditingController ctrl = TextEditingController();
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Create new folder'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Folder name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(_, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(_, true), child: const Text('Create')),
        ],
      ),
    );
    if (ok != true) return;
    final name = ctrl.text.trim();
    if (name.isEmpty) return;

    try {
      final newDir = Directory('${parent.path}/$name');
      await newDir.create();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Folder “$name” created')),
      );
      setState(() {}); // refresh UI
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Create failed: $e')),
      );
    }
  }

  Future<void> _renameEntity(FileSystemEntity entity) async {
    final TextEditingController ctrl =
    TextEditingController(text: entity.path.split('/').last);
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Rename'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'New name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(_, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(_, true), child: const Text('Rename')),
        ],
      ),
    );
    if (ok != true) return;
    final newName = ctrl.text.trim();
    if (newName.isEmpty) return;

    try {
      final parentPath = entity.parent.path;
      await entity.rename('$parentPath/$newName');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Rename successful')),
      );
      setState(() {});
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Rename failed: $e')),
      );
    }
  }

  Future<void> _deleteEntity(FileSystemEntity entity) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete'),
        content: Text(
            'Delete "${entity.path.split('/').last}"? This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(_, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(_, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true) return;

    try {
      await entity.delete(recursive: true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Deleted')),
      );
      setState(() {});
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Delete failed: $e')),
      );
    }
  }

  // -----------------------------------------------------------------
  // Favourite helpers (star icon)
  // -----------------------------------------------------------------
  Future<bool> _isFavourite(String path) => FavoritesManager.isFavourite(path);

  Future<void> _toggleFavourite(String path) async {
    await FavoritesManager.toggle(path);
    setState(() {}); // refresh UI so the star changes colour
  }

  // -----------------------------------------------------------------
  // Long‑press **folder** menu
  // -----------------------------------------------------------------
  Future<void> _showFolderMenu(Directory dir, Offset tapPosition) async {
    final choice = await showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
          tapPosition.dx, tapPosition.dy, tapPosition.dx, tapPosition.dy),
      items: const [
        PopupMenuItem(value: 'new', child: Text('Create folder')),
        PopupMenuItem(value: 'rename', child: Text('Rename')),
        PopupMenuItem(value: 'delete', child: Text('Delete')),
      ],
    );

    switch (choice) {
      case 'new':
        await _createFolder(dir);
        break;
      case 'rename':
        await _renameEntity(dir);
        break;
      case 'delete':
        await _deleteEntity(dir);
        break;
    // null (dismiss) → do nothing
    }
  }

  // -----------------------------------------------------------------
  // Long‑press **file** menu
  // -----------------------------------------------------------------
  Future<void> _showFileMenu(File file, Offset tapPosition) async {
    final choice = await showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
          tapPosition.dx, tapPosition.dy, tapPosition.dx, tapPosition.dy),
      items: const [
        PopupMenuItem(value: 'rename', child: Text('Rename')),
        PopupMenuItem(value: 'delete', child: Text('Delete')),
      ],
    );

    switch (choice) {
      case 'rename':
        await _renameEntity(file);
        break;
      case 'delete':
        await _deleteEntity(file);
        break;
    // null → nothing
    }
  }

  // -----------------------------------------------------------------
  // Helper that tells whether an entity should be shown (hidden‑files flag)
  // -----------------------------------------------------------------
  Future<bool> _shouldShow(FileSystemEntity entity) async {
    final bool showHidden = await SettingsManager.getShowHidden();
    if (showHidden) return true; // everything is visible

    final String name = entity.path.split('/').last;
    // Anything that starts with '.' is considered hidden on Android/Linux/macOS.
    return !name.startsWith('.');
  }

  // -----------------------------------------------------------------
  // Build a single child (folder OR file) – rounded Card + star + menus
  // -----------------------------------------------------------------
  Widget _buildChild(FileSystemEntity entity) {
    final String name = entity.path.split('/').last;
    final bool isDir = entity is Directory;
    Offset? tapPos; // will hold the global position for the long‑press menu

    if (isDir) {
      // ---------- Folder card ----------
      return GestureDetector(
        onTapDown: (details) => tapPos = details.globalPosition,
        onLongPress: () {
          if (tapPos != null) _showFolderMenu(entity as Directory, tapPos!);
        },
        child: Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 3,
          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
          child: ListTile(
            leading: const Icon(Icons.folder, color: Colors.amber),
            title: Text(name,
                style: const TextStyle(fontWeight: FontWeight.w600)),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              // ----- favourite star -----
              FutureBuilder<bool>(
                future: _isFavourite(entity.path),
                builder: (_, snap) {
                  final bool fav = snap.data ?? false;
                  return IconButton(
                    tooltip: fav ? 'Remove from favourites' : 'Add to favourites',
                    icon: Icon(
                      fav ? Icons.star : Icons.star_border,
                      color: fav ? Colors.yellow[700] : null,
                    ),
                    onPressed: () => _toggleFavourite(entity.path),
                  );
                },
              ),
              const Icon(Icons.chevron_right),
            ]),
            onTap: () {
              // Open a *new* page that shows the children of this sub‑folder
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => DirectoryContentView(rootDirectory: entity as Directory),
                ),
              );
            },
          ),
        ),
      );
    } else {
      // ---------- File card ----------
      return GestureDetector(
        onTapDown: (details) => tapPos = details.globalPosition,
        onLongPress: () {
          if (tapPos != null) _showFileMenu(entity as File, tapPos!);
        },
        child: Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 2,
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
          child: ListTile(
            leading: const Icon(Icons.insert_drive_file),
            title: Text(name),
            trailing: FutureBuilder<bool>(
              future: _isFavourite(entity.path),
              builder: (_, snap) {
                final bool fav = snap.data ?? false;
                return IconButton(
                  tooltip: fav ? 'Remove from favourites' : 'Add to favourites',
                  icon: Icon(
                    fav ? Icons.star : Icons.star_border,
                    color: fav ? Colors.yellow[700] : null,
                  ),
                  onPressed: () => _toggleFavourite(entity.path),
                );
              },
            ),
          ),
        ),
      );
    }
  }

  // -----------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<FileSystemEntity>>(
      future: widget.root.list(recursive: false, followLinks: false).toList(),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());

        final List<FileSystemEntity> all = snap.data!;

        // -------------------------------------------------
        // Apply the “show hidden” setting
        // -------------------------------------------------
        return FutureBuilder<List<bool>>(
          future: Future.wait(all.map(_shouldShow)),
          builder: (context, showSnap) {
            if (!showSnap.hasData) return const SizedBox.shrink();

            final List<bool> visibility = showSnap.data!;
            final List<FileSystemEntity> visible = [];
            for (int i = 0; i < all.length; i++) {
              if (visibility[i]) visible.add(all[i]);
            }

            // Sort folders first, then files (alphabetical inside each group)
            visible.sort((a, b) {
              if (a is Directory && b is File) return -1;
              if (a is File && b is Directory) return 1;
              return a.path.compareTo(b.path);
            });

            return Column(
              children: visible.map(_buildChild).toList(),
            );
          },
        );
      },
    );
  }
}
