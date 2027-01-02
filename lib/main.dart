import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'utils/colors.dart';
import 'pages/welcome_page.dart';
import 'pages/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: ".env");

  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['SUPABASE_PUBLISHABLE_KEY']!,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final session = Supabase.instance.client.auth.currentSession;
    
    return MaterialApp(
      title: 'DataDiecast',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.background,
        primaryColor: AppColors.primary,
        fontFamily: 'sans-serif',
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: NoPageTransitionBuilder(),
            TargetPlatform.iOS: NoPageTransitionBuilder(),
            TargetPlatform.linux: NoPageTransitionBuilder(),
            TargetPlatform.macOS: NoPageTransitionBuilder(),
            TargetPlatform.windows: NoPageTransitionBuilder(),
          },
        ),
      ),
      home: session == null
          ? const WelcomePage()
          : HomePage(
          username: session.user.userMetadata?['username'] as String? ?? 'username',
          ),
    );
  }
}

class NoPageTransitionBuilder extends PageTransitionsBuilder {
  const NoPageTransitionBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return child; // tanpa animasi
  }
}