import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/app_state.dart';
import 'providers/complaint_provider.dart';
import 'router.dart';
import 'services/api_service.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appState = AppState();
  await appState.load();
  runApp(CivicVoiceApp(appState));
}

class CivicVoiceApp extends StatefulWidget {
  const CivicVoiceApp(this.appState, {super.key});
  final AppState appState;

  @override
  State<CivicVoiceApp> createState() => _CivicVoiceAppState();
}

class _CivicVoiceAppState extends State<CivicVoiceApp> {
  final _router = buildRouter();

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: widget.appState),
      Provider(create: (_) => ApiService()),
      ChangeNotifierProvider(create: (c) => ComplaintProvider(c.read<ApiService>())),
      ChangeNotifierProvider(create: (c) => OfficialProvider(c.read<ApiService>())),
    ],
    child: MaterialApp.router(
      title: 'CivicVoice',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      routerConfig: _router,
      // Keep a phone-width column on wide browser windows.
      builder: (_, child) => ColoredBox(
        color: const Color(0xFF0B2545),
        child: Center(child: SizedBox(width: 480, child: child)),
      ),
    ),
  );
}
