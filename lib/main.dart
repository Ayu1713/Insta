import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'core/theme/instagram_theme.dart';
import 'data/repositories/insight_repository.dart';
import 'features/reel_player/reel_player_screen.dart';
import 'state/insight_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.black,
      systemNavigationBarDividerColor: Colors.black,
      systemNavigationBarIconBrightness: Brightness.light,
      // Android draws a translucent grey scrim over the gesture nav area
      // by default; disable it so the reel player's black bar reaches true
      // edge-to-edge (client feedback: "at bottom black should till last").
      systemNavigationBarContrastEnforced: false,
    ),
  );

  final repo = InsightRepository();
  final controller = InsightController(repo);
  await controller.init();

  runApp(
    ChangeNotifierProvider.value(
      value: controller,
      child: const ReelInsightsApp(),
    ),
  );
}

class ReelInsightsApp extends StatelessWidget {
  const ReelInsightsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Reel Insights',
      debugShowCheckedModeBanner: false,
      theme: IgTheme.light(),
      home: const ReelPlayerScreen(),
    );
  }
}
