import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:shelf_static/shelf_static.dart';
import 'package:canvas/handlers.dart';

// Configure routes.
final staticHandler = createStaticHandler(
  'public',
  defaultDocument: 'index.html',
);

final _router = Router()
  ..get('/', (Request request) {
    // Manually set params for home page
    return genericPageHandler(
      request.change(
        context: {
          'params': {'page': 'home'},
        },
      ),
    );
  })
  ..get('/dashboard', dashboardHandler)
  ..get('/page-builder', pageBuilderHandler)
  ..post('/page-builder', pageBuilderPostHandler)
  ..get('/echo/<message>', echoHandler)
  ..get('/<page|>', genericPageHandler);

// ...handlers are now in lib/handlers.dart...

void main(List<String> args) async {
  final ip = InternetAddress.anyIPv4;

  // Serve static files first, then route other requests
  final handler = Cascade().add(staticHandler).add(_router.call).handler;

  final pipeline = Pipeline().addMiddleware(logRequests()).addHandler(handler);

  final port = int.parse(Platform.environment['PORT'] ?? '8080');
  final server = await serve(pipeline, ip, port);
  print('Server listening on port ${server.port}');
}
