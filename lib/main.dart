import 'package:flutter/material.dart';
import 'app.dart';
import 'data/site_content_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final content = await SiteContentRepository.loadFromAssets();
  runApp(KjNowickiApp(content: content));
}
