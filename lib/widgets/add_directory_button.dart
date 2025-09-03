// lib/widgets/add_directory_button.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

class AddDirectoryButton extends StatelessWidget {
  final void Function(Directory dir) onDirectoryPicked;

  const AddDirectoryButton({Key? key, required this.onDirectoryPicked}) : super(key: key);

  Future<void> _pickFolder(BuildContext context) async {
    final String? path = await FilePicker.platform.getDirectoryPath();
    if (path == null) return;
    onDirectoryPicked(Directory(path));
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Add a directory to browse',
      icon: const Icon(Icons.add),
      onPressed: () => _pickFolder(context),
    );
  }
}
