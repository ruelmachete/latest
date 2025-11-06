import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:handwave_app/theme_manager.dart';
import 'package:handwave_app/widgets/display_manager.dart';
import 'package:handwave_app/screens/landing_page.dart';
import 'package:handwave_app/screens/signup_screen.dart';
import 'package:handwave_app/screens/login_page.dart';
import 'package:handwave_app/screens/main_screen.dart';
import 'package:handwave_app/screens/settings_screen.dart';
import 'package:handwave_app/screens/home_page.dart';
import 'package:handwave_app/screens/camera_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final isLoggedIn = prefs.getBool("isLoggedIn") ?? false;

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => ThemeManager()),
        ChangeNotifierProvider(create: (context) => DisplayManager()),
      ],
      child: MyApp(isLoggedIn: isLoggedIn),
    ),
  );
}

// ---------------- THEMING ----------------
final TextTheme baseTextTheme = const TextTheme(
  displayLarge: TextStyle(fontSize: 57.0),
  displayMedium: TextStyle(fontSize: 45.0),
  displaySmall: TextStyle(fontSize: 36.0),
  headlineLarge: TextStyle(fontSize: 32.0),
  headlineMedium: TextStyle(fontSize: 28.0),
  headlineSmall: TextStyle(fontSize: 24.0),
  titleLarge: TextStyle(fontSize: 22.0, fontWeight: FontWeight.bold),
  titleMedium: TextStyle(fontSize: 16.0, fontWeight: FontWeight.w500),
  titleSmall: TextStyle(fontSize: 14.0, fontWeight: FontWeight.bold),
  bodyLarge: TextStyle(fontSize: 16.0),
  bodyMedium: TextStyle(fontSize: 14.0),
  bodySmall: TextStyle(fontSize: 12.0),
  labelLarge: TextStyle(fontSize: 14.0, fontWeight: FontWeight.w500),
  labelMedium: TextStyle(fontSize: 12.0),
  labelSmall: TextStyle(fontSize: 11.0),
);

// Color Schemes
const ColorScheme normalContrastLightScheme = ColorScheme.light(
  primary: Color(0xFF0A2FAA),
  background: Colors.white,
  surface: Colors.white,
  onBackground: Color(0xFF1C1B1F),
  onSurface: Color(0xFF1C1B1F),
);

const ColorScheme highContrastLightScheme = ColorScheme.light(
  primary: Color(0xFF0000FF),
  background: Colors.white,
  surface: Colors.white,
  onBackground: Colors.black,
  onSurface: Colors.black,
);

const ColorScheme normalContrastDarkScheme = ColorScheme.dark(
  primary: Color(0xFF42A5F5),
  background: Color(0xFF121212),
  surface: Color(0xFF121212),
  onBackground: Color(0xFFE6E1E5),
  onSurface: Color(0xFFE6E1E5),
);

const ColorScheme highContrastDarkScheme = ColorScheme.dark(
  primary: Color(0xFF66B2FF),
  background: Colors.black,
  surface: Colors.black,
  onBackground: Colors.white,
  onSurface: Colors.white,
);

// ---------------- APP ROOT ----------------
class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  const MyApp({Key? key, required this.isLoggedIn}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer2<ThemeManager, DisplayManager>(
      builder: (context, themeManager, displayManager, child) {
        final isHighContrast = displayManager.contrastLevel == AppContrast.high;

        final lightScheme = isHighContrast
            ? highContrastLightScheme
            : normalContrastLightScheme;
        final darkScheme =
            isHighContrast ? highContrastDarkScheme : normalContrastDarkScheme;

        final baseLightTheme = ThemeData.from(
          colorScheme: lightScheme,
          textTheme: baseTextTheme,
        ).copyWith(
          appBarTheme: AppBarTheme(
            elevation: 0,
            backgroundColor: lightScheme.surface,
            foregroundColor: lightScheme.onSurface,
          ),
        );

        final baseDarkTheme = ThemeData.from(
          colorScheme: darkScheme,
          textTheme: baseTextTheme,
        ).copyWith(
          appBarTheme: AppBarTheme(
            elevation: 0,
            backgroundColor: darkScheme.surface,
            foregroundColor: darkScheme.onSurface,
          ),
        );

        return MaterialApp(
          title: 'HandWave',
          debugShowCheckedModeBanner: false,
          theme: baseLightTheme.copyWith(
            textTheme: baseLightTheme.textTheme.apply(
              fontSizeFactor: displayManager.textScaleFactor,
            ),
          ),
          darkTheme: baseDarkTheme.copyWith(
            textTheme: baseDarkTheme.textTheme.apply(
              fontSizeFactor: displayManager.textScaleFactor,
            ),
          ),
          themeMode: themeManager.themeMode,
          initialRoute: isLoggedIn ? '/main' : '/landing',
          routes: {
            '/landing': (context) => LandingPage(),
            '/signup': (context) => SignUpScreen(),
            '/login': (context) => LoginPage(),
            '/home': (context) => HomePage(),
            '/camera': (context) => CameraScreen(),
            '/main': (context) => MainScreen(),
            '/settings': (context) => SettingsScreen(),
          },
        );
      },
    );
  }
}
