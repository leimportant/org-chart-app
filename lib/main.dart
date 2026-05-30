import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'config/env.dart';
import 'l10n/app_strings.dart';
import 'pages/home_page.dart';
import 'pages/onboarding_page.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Env.load();
  await _initFirebase();
  await AppStrings.init();
  await NotificationService.init();
  if (!kIsWeb) MobileAds.instance.initialize();
  final prefs = await SharedPreferences.getInstance();
  final showOnboarding = prefs.getBool('onboarding_done') != true;
  final isDark = prefs.getBool('dark_mode') ?? false;
  runApp(OrgChartApp(showOnboarding: showOnboarding, isDark: isDark));
}

Future<void> _initFirebase() async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {
    // Firebase init failed — app still works without it
  }
}

class OrgChartApp extends StatefulWidget {
  final bool showOnboarding;
  final bool isDark;
  const OrgChartApp({super.key, required this.showOnboarding, required this.isDark});

  // ignore: library_private_types_in_public_api
  static _OrgChartAppState? of(BuildContext context) => context.findAncestorStateOfType<_OrgChartAppState>();

  @override
  State<OrgChartApp> createState() => _OrgChartAppState();
}

class _OrgChartAppState extends State<OrgChartApp> with WidgetsBindingObserver {
  late bool _isDark;

  @override
  void initState() {
    super.initState();
    _isDark = widget.isDark;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      // App going to background — schedule reminder
      NotificationService.showReminder();
    } else if (state == AppLifecycleState.resumed) {
      // App back — cancel pending notifications
      NotificationService.cancelAll();
    }
  }

  bool get isDark => _isDark;

  void toggleDarkMode() async {
    setState(() => _isDark = !_isDark);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', _isDark);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appTitle,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        textTheme: GoogleFonts.poppinsTextTheme(),
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
        brightness: Brightness.dark,
      ),
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      home: widget.showOnboarding ? const _OnboardingWrapper() : const HomePage(),
    );
  }
}

class _OnboardingWrapper extends StatelessWidget {
  const _OnboardingWrapper();

  @override
  Widget build(BuildContext context) {
    return OnboardingPage(
      onComplete: () async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('onboarding_done', true);
        if (!context.mounted) return;
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomePage()));
      },
    );
  }
}
