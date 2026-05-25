import 'package:flutter/material.dart';

import 'domain/demo_design_system_loader.dart';
import 'ui/pages/design_system_story_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const DemoDesignSystemLoader loader = DemoDesignSystemLoader();
  final LoadedDemoDesignSystem initialDesignSystem = await loader.load(
    DemoDesignSystemType.defaultDs,
  );

  runApp(
    DesignSystemStoryApp(
      initialDesignSystem: initialDesignSystem,
      loader: loader,
    ),
  );
}
