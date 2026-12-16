import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/theme/app_theme.dart';
import 'screens/auth_screen.dart';
import 'screens/main_shell_screen.dart';
import 'screens/note_form_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/stress_picker_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  runApp(const PekaApp());
}

class PekaApp extends StatelessWidget {
  const PekaApp({super.key});

  // Ukuran layar acuan desain Figma (Android Compact).
  static const double lebarHp = 412;
  static const double tinggiHp = 917;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PEKA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.terang,
      builder: (context, child) {
        return LayoutBuilder(
          builder: (context, batas) {
            final lebar = batas.maxWidth < lebarHp ? batas.maxWidth : lebarHp;
            final tinggi = batas.maxHeight < tinggiHp
                ? batas.maxHeight
                : tinggiHp;
            return ColoredBox(
              color: const Color(0xFFE8E2D6),
              child: Center(
                child: MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(size: Size(lebar, tinggi)),
                  child: SizedBox(
                    width: lebar,
                    height: tinggi,
                    child: child ?? const SizedBox.shrink(),
                  ),
                ),
              ),
            );
          },
        );
      },
      initialRoute: '/',
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/':
            return MaterialPageRoute(builder: (_) => const SplashScreen());
          case '/auth':
            return MaterialPageRoute(builder: (_) => const AuthScreen());
          case '/stress-picker':
            return MaterialPageRoute(
              builder: (_) => const StressPickerScreen(),
            );
          case '/note-form':
            final args = settings.arguments as Map<String, dynamic>?;
            return MaterialPageRoute(
              builder: (_) => NoteFormScreen(
                initialStressLevel: (args?['stressLevel'] ?? 3) as int,
              ),
            );
          case '/home':
            return MaterialPageRoute(builder: (_) => const MainShellScreen());
          default:
            return MaterialPageRoute(builder: (_) => const SplashScreen());
        }
      },
    );
  }
}
