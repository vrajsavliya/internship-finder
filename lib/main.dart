import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'theme/app_theme.dart';
import 'theme/app_colors.dart';
import 'screens/splash_screen.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase initialization error: $e');
  }

  // Load .env using flutter_dotenv (reads from Flutter asset bundle)
  // Primary: dotenv.load() uses rootBundle internally
  // Fallback: manually load via rootBundle then call loadFromString()
  try {
    await dotenv.load(fileName: '.env');
    debugPrint('[ENV] Loaded via dotenv.load(). Key present: ${dotenv.env.containsKey("GROK_API_KEY")}');
  } catch (e) {
    debugPrint('[ENV] dotenv.load() failed: $e — trying manual rootBundle load...');
    try {
      final raw = await rootBundle.loadString('.env');
      dotenv.loadFromString(envString: raw);
      debugPrint('[ENV] Loaded via loadFromString(). Key present: ${dotenv.env.containsKey("GROK_API_KEY")}');
    } catch (e2) {
      debugPrint('[ENV] Both load methods failed: $e2');
    }
  }

  runApp(const ProviderScope(child: InternFinderApp()));
}

class InternFinderApp extends StatelessWidget {
  const InternFinderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Internship Finder',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      builder: (context, child) => ResponsiveBreakpoints.builder(
        child: Container(
          color: AppColors.background,
          child: MaxWidthBox(
            maxWidth: 1200,
            child: child!,
          ),
        ),
        breakpoints: [
          const Breakpoint(start: 0, end: 450, name: MOBILE),
          const Breakpoint(start: 451, end: 800, name: TABLET),
          const Breakpoint(start: 801, end: 1920, name: DESKTOP),
          const Breakpoint(start: 1921, end: double.infinity, name: '4K'),
        ],
      ),
      home: const SplashScreen(),
    );
  }
}
