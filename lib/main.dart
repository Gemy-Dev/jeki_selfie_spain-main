import 'package:flutter/material.dart';
import 'package:jeki_selfie_spain/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'services/api_service.dart';
import 'services/storage_service.dart';
import 'services/camera_service.dart';
import 'providers/verification_provider.dart';
import 'screens/verification_screen.dart';
import 'screens/history_screen.dart';
import 'theme/app_theme.dart';
import 'services/deep_link_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storageService = StorageService();
  await storageService.init();

  final deepLinkService = DeepLinkService();
  await deepLinkService.init();

  runApp(MyApp(deepLinkService: deepLinkService));
}

class MyApp extends StatelessWidget {
  final DeepLinkService deepLinkService;

  const MyApp({super.key, required this.deepLinkService});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<DeepLinkService>.value(value: deepLinkService),
        Provider<ApiService>(
          create: (_) => ApiService(),
          dispose: (_, apiService) => apiService.dispose(),
        ),
        Provider<StorageService>(create: (_) => StorageService()),
        Provider<CameraService>(create: (_) => CameraService()),
        ChangeNotifierProxyProvider3<
          ApiService,
          StorageService,
          CameraService,
          VerificationProvider
        >(
          create: (context) => VerificationProvider(
            apiService: context.read<ApiService>(),
            storageService: context.read<StorageService>(),
            cameraService: context.read<CameraService>(),
          ),
          update:
              (context, apiService, storageService, cameraService, previous) =>
                  previous ??
                  VerificationProvider(
                    apiService: apiService,
                    storageService: storageService,
                    cameraService: cameraService,
                  ),
        ),
      ],
      child: Consumer<VerificationProvider>(
        builder: (context, provider, _) {
          return MaterialApp(
            title: 'JEKI SELFIE Spain',
            debugShowCheckedModeBanner: false,
            locale: const Locale('en'),
            supportedLocales: const [Locale('en'), Locale('ar')],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.light,
            // Start directly on verification screen like extension
            initialRoute: '/verification',
            routes: {
              '/verification': (context) => const VerificationScreen(),
              '/history': (context) => const HistoryScreen(),
            },
            home: const VerificationScreen(),
          );
        },
      ),
    );
  }
}
