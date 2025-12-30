import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/auth_provider.dart';
import 'providers/transaction_provider.dart';
import 'providers/category_provider.dart';
import 'providers/theme_provider.dart';

import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TransactionProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MoneyTrack',

      /// 🌟 FONT CUSTOM GLOBAL
      theme: themeProvider.lightTheme.copyWith(
        textTheme: GoogleFonts.poppinsTextTheme(
          themeProvider.lightTheme.textTheme,
        ),
      ),

      darkTheme: themeProvider.darkTheme.copyWith(
        textTheme: GoogleFonts.poppinsTextTheme(
          themeProvider.darkTheme.textTheme,
        ),
      ),

      themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,

      home: const AuthCheck(),
    );
  }
}

class AuthCheck extends StatefulWidget {
  const AuthCheck({super.key});

  @override
  State<AuthCheck> createState() => _AuthCheckState();
}

class _AuthCheckState extends State<AuthCheck> {
  final LocalAuthentication _localAuth = LocalAuthentication();
  bool _isCheckingAuth = true;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.checkLoginStatus();

    if (!mounted) return;

    if (authProvider.isLoggedIn) {
      final prefs = await SharedPreferences.getInstance();
      final isBiometricEnabled = prefs.getBool('isBiometricEnabled') ?? false;

      if (isBiometricEnabled) {
        await _authenticateWithBiometrics();
      } else {
        _navigateToHome();
      }
    } else {
      _navigateToLogin();
    }

    if (mounted) {
      setState(() => _isCheckingAuth = false);
    }
  }

  Future<void> _authenticateWithBiometrics() async {
    try {
      final authenticated = await _localAuth.authenticate(
        localizedReason: 'Scan your fingerprint or face to unlock MoneyTrack',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );

      authenticated ? _navigateToHome() : _logoutAndGoLogin();
    } catch (e) {
      _logoutAndGoLogin();
    }
  }

  void _logoutAndGoLogin() {
    Provider.of<AuthProvider>(context, listen: false).logout();
    _navigateToLogin();
  }

  void _navigateToHome() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  void _navigateToLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: _isCheckingAuth
            ? const CircularProgressIndicator()
            : const SizedBox.shrink(),
      ),
    );
  }
}
