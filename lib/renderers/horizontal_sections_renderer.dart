import 'package:markdown/markdown.dart' as md;

Map<String, String> renderHorizontalSections(String markdownContent) {
  final Map<String, String> sections = {};

  // Regular expression to match the front matter block
  final RegExp frontMatterRegex = RegExp(r'^---[\s\S]*?---');
  String contentWithoutFrontMatter = markdownContent.replaceFirst(
    frontMatterRegex,
    '',
  );

  String currentSectionName = '';
  String currentSectionContent = '';

  // Split the content by lines and process them to identify horizontal sections
  List<String> lines = contentWithoutFrontMatter.split('\n');
  for (int i = 0; i < lines.length; i++) {
    String line = lines[i];
    Match? sectionMatch = RegExp(r'^#\s*(\w+)').firstMatch(line);
    if (sectionMatch != null) {
      if (currentSectionName.isNotEmpty) {
        sections['${currentSectionName.toLowerCase()}_content'] = md
            .markdownToHtml(currentSectionContent.trim());
      }
      currentSectionName = sectionMatch.group(1)!;
      currentSectionContent = '';
    } else {
      currentSectionContent += '$line\n';
    }
  }

  // Add the last section
  if (currentSectionName.isNotEmpty) {
    sections['${currentSectionName.toLowerCase()}_content'] = md.markdownToHtml(
      currentSectionContent.trim(),
    );
  }

  // If no horizontal sections were found, assume the entire content is 'body_content'
  if (sections.isEmpty && contentWithoutFrontMatter.trim().isNotEmpty) {
    sections['body_content'] = md.markdownToHtml(
      contentWithoutFrontMatter.trim(),
    );
  }

  return sections;
}
