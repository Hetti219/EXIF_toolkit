import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:permission_handler/permission_handler.dart';
import 'core/services/injection_container.dart' as di;
import 'features/authentication/presentation/pages/login_page.dart';
import 'features/authentication/presentation/pages/signup_page.dart';
import 'features/exif_management/presentation/pages/home_page.dart';
import 'firebase_options.dart';
import 'app_messenger.dart';
import 'auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final bool firebaseReady = await _initializeFirebase();
  await di.init();
  await Permission.manageExternalStorage.request();

  runApp(EXIFDataManipulatorApp(firebaseReady: firebaseReady));
}

/// Initializes Firebase and reports whether it is ready to be used.
///
/// The app is initialized with the values injected at build time when they are
/// available and with the native configuration otherwise. A failure is not
/// fatal: the app starts and explains what is missing instead of showing an
/// empty screen.
Future<bool> _initializeFirebase() async {
  try {
    if (DefaultFirebaseOptions.isConfigured) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } else {
      await Firebase.initializeApp();
    }
    return true;
  } catch (error, stackTrace) {
    debugPrint('Firebase could not be initialized: $error');
    FlutterError.reportError(
      FlutterErrorDetails(exception: error, stack: stackTrace),
    );
    return false;
  }
}

class EXIFDataManipulatorApp extends StatelessWidget {
  const EXIFDataManipulatorApp({super.key, this.firebaseReady = true});

  /// Whether Firebase could be initialized.
  final bool firebaseReady;

  @override
  Widget build(BuildContext context) {
    //Themes
    final lightTheme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF1877F2),
        brightness: Brightness.light,
      ),
      textTheme: GoogleFonts.robotoTextTheme(
        const TextTheme(
          headlineMedium: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
          bodyMedium: TextStyle(
            fontSize: 16,
            color: Colors.black,
          ),
          labelLarge: TextStyle(
            color: Colors.black,
          ),
        ),
      ),
      listTileTheme: const ListTileThemeData(textColor: Colors.black),
      scaffoldBackgroundColor: Colors.white,
      // White background
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF1877F2),
        elevation: 1,
        titleTextStyle: TextStyle(
          fontFamily: 'Roboto',
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1877F2),
          foregroundColor: Colors.white,
        ),
      ),

      pageTransitionsTheme: PageTransitionsTheme(
        builders: Map<TargetPlatform, PageTransitionsBuilder>.fromIterable(
          TargetPlatform.values,
          value: (dynamic _) => const CupertinoPageTransitionsBuilder(),
        ),
      ),
    );

    final darkTheme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF1877F2),
        brightness: Brightness.dark,
      ),
      textTheme: GoogleFonts.robotoTextTheme(
        const TextTheme(
          headlineMedium: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.black, // Switch text color to white
          ),
          bodyMedium: TextStyle(
            fontSize: 16,
            color: Colors.white, // Switch text color to white
          ),
          labelLarge: TextStyle(
            color: Colors.black,
          ),
        ),
      ),
      listTileTheme: const ListTileThemeData(textColor: Colors.white),
      scaffoldBackgroundColor: const Color(0xFF212121),
      // Dark background

      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF1877F2), // Maintain app bar color
        elevation: 1,
        titleTextStyle: TextStyle(
          fontFamily: 'Roboto',
          color: Colors.black, // Switch text color to black
          fontWeight: FontWeight.bold,
        ),
        iconTheme:
            IconThemeData(color: Colors.black), // Switch icon color to black
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white, // Inverse button background color
          foregroundColor: const Color(0xFF1877F2), // Inverse button text color
        ),
      ),

      pageTransitionsTheme: PageTransitionsTheme(
        builders: Map<TargetPlatform, PageTransitionsBuilder>.fromIterable(
          TargetPlatform.values,
          value: (dynamic _) => const CupertinoPageTransitionsBuilder(),
        ),
      ),
    );

    return MaterialApp(
      scaffoldMessengerKey: appMessengerKey,
      supportedLocales: const [Locale('en')],
      title: 'EXIF Toolkit',
      theme: lightTheme,
      darkTheme: darkTheme,
      home: firebaseReady
          ? const AuthGate()
          : const FirebaseSetupRequiredPage(),
      routes: {
        '/signup_page': (context) => const SignupPage(),
        '/login_page': (context) => const LoginPage(),
        '/home_page': (context) => const HomePage(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}

/// Shown when Firebase is not configured.
///
/// Without a Firebase project the app cannot sign a user in, so it explains
/// what has to be configured instead of failing with an empty screen.
class FirebaseSetupRequiredPage extends StatelessWidget {
  const FirebaseSetupRequiredPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('Setup required', style: theme.textTheme.headlineMedium),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Icon(Icons.cloud_off, size: 72),
              const SizedBox(height: 16),
              Text(
                'This build is not connected to a Firebase project.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              Text(
                'Add google-services.json to android/app/ or build with the '
                'FIREBASE_API_KEY, FIREBASE_APP_ID, FIREBASE_PROJECT_ID, '
                'FIREBASE_MESSAGING_SENDER_ID, FIREBASE_AUTH_DOMAIN and '
                'FIREBASE_STORAGE_BUCKET dart-define values.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
