import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'dart:io';
import 'package:yaml/yaml.dart';
import 'package:mustache_template/mustache_template.dart';
import 'package:canvas/renderers/horizontal_sections_renderer.dart';

Response pageBuilderHandler(Request request) {
  final templatePath = 'public/templates/content/page_builder.mustache';
  final templateFile = File(templatePath);
  final templateContent = templateFile.readAsStringSync();
  final template = Template(templateContent, htmlEscapeValues: false);
  final templateData = {'title': 'Page Builder'};
  final output = template.renderString(templateData);
  return Response.ok(output, headers: {'content-type': 'text/html'});
}

Response dashboardHandler(Request request) {
  final templatePath = 'public/templates/content/dashboard.mustache';
  final templateFile = File(templatePath);
  final templateContent = templateFile.readAsStringSync();
  final template = Template(templateContent, htmlEscapeValues: false);

  final templateData = {'title': 'Dashboard'};

  final output = template.renderString(templateData);
  return Response.ok(output, headers: {'content-type': 'text/html'});
}

Future<Response> genericPageHandler(Request request) async {
  final page = request.params['page'] ?? 'home';
  String mdPath;
  String layoutName;

  if (page == 'dashboard') {
    mdPath = 'public/data/content/dashboard.md';
    layoutName = 'dashboard';
  } else {
    mdPath = 'public/data/$page/$page.md';
    layoutName = 'horizontal_sections';
  }

  final mdFile = File(mdPath);
  if (!await mdFile.exists()) {
    return Response.notFound('Page not found');
  }

  String markdownContent = await mdFile.readAsString();

  // Regular expression to match the front matter block
  final RegExp frontMatterRegex = RegExp(r'^---([\s\S]*?)---');
  Match? frontMatterMatch = frontMatterRegex.firstMatch(markdownContent);

  Map<String, dynamic> frontMatter = {};
  String content = markdownContent;

  if (frontMatterMatch != null) {
    // Extract the front matter content
    String frontMatterContent = frontMatterMatch.group(1)!.trim();

    // Parse the YAML front matter
    var yamlMap = loadYaml(frontMatterContent);
    if (yamlMap is YamlMap) {
      frontMatter = Map<String, dynamic>.from(yamlMap);
    }

    // Get the content of the markdown file (after the front matter)
    content = markdownContent.substring(frontMatterMatch.end).trim();
  }

  // Extract layout and other metadata from front matter
  final title =
      frontMatter['title'] ?? page[0].toUpperCase() + page.substring(1);

  // Load the layout template
  final layoutPath = 'public/layouts/$layoutName.mustache';
  final layoutFile = File(layoutPath);
  String layoutContent = await layoutFile.readAsString();
  final layoutTemplate = Template(layoutContent, htmlEscapeValues: false);

  // Render the Markdown content into sections
  Map<String, String> renderedSections = renderHorizontalSections(content);

  // Prepare data for the layout template
  final Map<String, dynamic> templateData = {
    'title': title,
  }..addAll(renderedSections); // Add all rendered sections to the template data

  // Render the layout template with the content
  final output = layoutTemplate.renderString(templateData);

  return Response.ok(output, headers: {'content-type': 'text/html'});
}

Response echoHandler(Request request) {
  final message = request.params['message'];
  return Response.ok('$message\\n');
}
