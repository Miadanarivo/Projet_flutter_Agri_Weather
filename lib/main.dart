import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'l10n/app_localizations.dart';
import 'screens/login_screen.dart';
import 'screens/admin_dashboard_screen.dart';
import 'screens/home_screen.dart';
import 'services/admin_storage_service.dart';
import 'services/language_service.dart';
import 'services/localization_fallback_delegate.dart';
import 'services/user_storage_service.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('fr_FR', null);
  await initializeDateFormatting('en_US', null);
  await initializeDateFormatting('mg_MG', null);
  final languageService = LanguageService();
  await languageService.loadLanguage();
  runApp(
    ChangeNotifierProvider.value(value: languageService, child: const MyApp()),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final languageService = Provider.of<LanguageService>(context);
    return MaterialApp(
      title: languageService.getText('appTitle'),
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      // Utiliser systemLocale pour Flutter (Material/Widgets/Cupertino)
      // et currentLocale pour AppLocalizations (nos traductions personnalisées)
      locale: languageService.systemLocale,
      supportedLocales: const [Locale('fr'), Locale('en'), Locale('mg')],
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        SystemLocalizationsFallbackDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAdminSession();
  }

  Future<void> _checkAdminSession() async {
    final isAdminLoggedIn = await AdminStorageService.isAdminLoggedIn();
    final isUserLoggedIn = await UserStorageService.isUserLoggedIn();

    if (!mounted) return;

    if (isAdminLoggedIn) {
      final adminData = await AdminStorageService.getAdminData();
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => AdminDashboardScreen(
            adminData: {
              'id': 1,
              'nom': adminData?['nom'] ?? 'AVOTRA',
              'email': adminData?['email'] ?? 'avotra0403@gmail.com',
              'role': adminData?['role'] ?? 'super_admin',
            },
            token: 'admin_token',
          ),
        ),
      );
    } else if (isUserLoggedIn) {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.primary, AppColors.primaryDark],
          ),
        ),
        child: const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        ),
      ),
    );
  }
}
