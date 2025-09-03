// Home block implementation

import 'dart:io';
import 'package:markdown/markdown.dart';

class HomeBlock {
  Future<String> loadMarkdownContent(String path) async {
    final file = File(path);
    if (await file.exists()) {
      final markdown = await file.readAsString();
      return markdownToHtml(markdown);
    }
    return '<p>Content not found.</p>';
  }
}
