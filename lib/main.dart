import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'presentation/home/home_page.dart';
import 'presentation/providers.dart';
import 'services/local_app_notifier.dart';

void main() {
  runApp(
    ProviderScope(
      overrides: [appNotifierProvider.overrideWithValue(LocalAppNotifier())],
      child: const ProjectOrangeApp(),
    ),
  );
}

class ProjectOrangeApp extends StatelessWidget {
  const ProjectOrangeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'project_orange',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const HomePage(),
    );
  }
}