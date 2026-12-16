import 'package:flutter/foundation.dart';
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

  @override
  Widget build(BuildContext context) {
    final bool pakaiFrameHp =
        kIsWeb ||
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.macOS;

    return MaterialApp(
      title: 'PEKA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.terang,
      builder: (context, child) {
        final konten = child ?? const SizedBox.shrink();
        if (!pakaiFrameHp) return konten;

        return Scaffold(
          backgroundColor: const Color(0xFF1F1D1B),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              child: FittedBox(
                fit: BoxFit.contain,
                child: Container(
                  width: 400,
                  height: 850,
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111111),
                    borderRadius: BorderRadius.circular(46),
                    border: Border.all(
                      color: const Color(0xFF3A3734),
                      width: 3,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black54,
                        blurRadius: 30,
                        offset: Offset(0, 14),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(36),
                    child: MediaQuery(
                      data: MediaQuery.of(context).copyWith(
                        size: const Size(378, 828),
                        padding: const EdgeInsets.only(top: 28, bottom: 12),
                      ),
                      child: Column(
                        children: [
                          // Status bar Android + kamera punch-hole
                          Container(
                            height: 30,
                            color: PekaColors.krim,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  '15:05',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: PekaColors.cokelat,
                                  ),
                                ),
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF1A1A1A),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const Row(
                                  children: [
                                    Icon(
                                      Icons.signal_cellular_alt,
                                      size: 14,
                                      color: PekaColors.cokelat,
                                    ),
                                    SizedBox(width: 4),
                                    Icon(
                                      Icons.wifi,
                                      size: 14,
                                      color: PekaColors.cokelat,
                                    ),
                                    SizedBox(width: 4),
                                    Icon(
                                      Icons.battery_full,
                                      size: 14,
                                      color: PekaColors.cokelat,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Expanded(child: konten),
                          // Navigation pill Android bawah
                          Container(
                            height: 18,
                            color: PekaColors.krim,
                            alignment: Alignment.center,
                            child: Container(
                              width: 110,
                              height: 4,
                              decoration: BoxDecoration(
                                color: const Color(0xFF9E968C),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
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
