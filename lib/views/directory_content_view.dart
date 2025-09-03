// lib/views/directory_content_view.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:vortex/widgets/directory_tree.dart';

class DirectoryContentView extends StatelessWidget {
  final Directory rootDirectory;
  const DirectoryContentView({Key? key, required this.rootDirectory}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final title = rootDirectory.path.split('/').last;
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: DirectoryTree(root: rootDirectory),
        ),
      ),
    );
  }
}
