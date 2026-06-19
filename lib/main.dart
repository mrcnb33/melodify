import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_strings.dart';
import 'data/datasources/local/local_storage_datasource.dart';
import 'data/services/audio_player_service.dart';
import 'presentation/screens/app_shell.dart';

/// Global audio handler instance, initialized before app start.
late final MelodifyAudioHandler audioHandler;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set system UI appearance
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Color(0xFF0F0F0F),
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  // Lock orientation to portrait (optional, remove for tablet support)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize Hive local storage
  await Hive.initFlutter();
  await LocalStorageDataSource.initialize();

  // Initialize audio service for background playback & notification controls.
  // This registers a media session with the OS so music continues
  // when the app is minimized or the screen is off.
  audioHandler = await AudioService.init(
    builder: () => MelodifyAudioHandler(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.melodify.audio',
      androidNotificationChannelName: 'Melodify Music',
      androidNotificationOngoing: true,
      androidStopForegroundOnPause: true,
      androidNotificationIcon: 'mipmap/ic_launcher',
    ),
  );

  runApp(
    ProviderScope(
      overrides: [],
      child: MelodifyApp(),
    ),
  );
}

/// Root application widget.
class MelodifyApp extends StatelessWidget {
  const MelodifyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const AppShell(),
    );
  }
}
