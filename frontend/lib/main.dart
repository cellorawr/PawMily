import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/api/api_client.dart';
import 'core/api/auth_service.dart';
import 'core/data/favorites_store.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_text.dart';
import 'core/widgets/device_frame.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/register_screen.dart';
import 'features/auth/screens/welcome_screen.dart';
import 'features/shell/screens/main_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Layar penuh: konten digambar sampai belakang status bar sehingga posisi
  // elemen sama dengan frame Figma (logo/judul berada pada y yang sama).
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
      systemNavigationBarContrastEnforced: false,
    ),
  );

  // Pulihkan sesi login (token tersimpan) sebelum layar pertama dipilih.
  await ApiClient.instance.init();
  final loggedIn = await AuthService.restore();

  runApp(PawMilyApp(startLoggedIn: loggedIn));
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class PawMilyApp extends StatefulWidget {
  const PawMilyApp({super.key, this.startLoggedIn = false});

  final bool startLoggedIn;

  @override
  State<PawMilyApp> createState() => _PawMilyAppState();
}

class _PawMilyAppState extends State<PawMilyApp> {
  @override
  void initState() {
    super.initState();
    ApiClient.instance.sessionExpired.addListener(_onSessionExpired);
  }

  @override
  void dispose() {
    ApiClient.instance.sessionExpired.removeListener(_onSessionExpired);
    super.dispose();
  }

  /// Server menolak token (kedaluwarsa/dicabut): kembali ke Welcome.
  Future<void> _onSessionExpired() async {
    await AuthService.clearLocal();
    favoritesStore.clear();
    navigatorKey.currentState?.pushNamedAndRemoveUntil(WelcomeScreen.routeName, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'PawMily',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: AppText.fontFamily,
        scaffoldBackgroundColor: AppColors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          surface: AppColors.white,
        ),
        splashFactory: InkRipple.splashFactory,
      ),
      builder: (context, child) => DeviceFrame(child: child!),
      initialRoute: widget.startLoggedIn ? MainShell.routeName : WelcomeScreen.routeName,
      routes: {
        WelcomeScreen.routeName: (_) => const WelcomeScreen(),
        LoginScreen.routeName: (_) => const LoginScreen(),
        RegisterScreen.routeName: (_) => const RegisterScreen(),
        MainShell.routeName: (_) => const MainShell(),
      },
    );
  }
}
