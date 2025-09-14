import 'package:flutter/material.dart';
import '../presentation/splash_screen/splash_screen.dart';
import '../presentation/main_screen/main_screen.dart';
import '../presentation/saved_quotes_screen/saved_quotes_screen.dart';

class AppRoutes {
  static const String initial = '/';
  static const String splash = '/splash-screen';
  static const String mainScreen = '/main-screen';
  static const String savedQuotes = '/saved-quotes';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const SplashScreen(),
    splash: (context) => const SplashScreen(),
    mainScreen: (context) => const MainScreen(),
    savedQuotes: (context) => const SavedQuotesScreen(),
  };
}
