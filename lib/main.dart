import 'package:dustbin_finder/framework/utils/app_colors.dart';
import 'package:dustbin_finder/framework/utils/app_strings.dart';
import 'package:dustbin_finder/ui/splash/splash_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'framework/core/config/environment.dart';
import 'framework/core/di/injection.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const ProviderScope(child: DustbinApp()));
  debugPrint('Dustbin Finder environment: ${EnvironmentConfig.name}');
  debugPrint('API base URL: ${EnvironmentConfig.baseUrl}');
}

class DustbinApp extends StatelessWidget {
  const DustbinApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = AppColors.primary;
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
        scaffoldBackgroundColor: AppColors.scaffoldColor,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.appBarBackgroundColor,
          centerTitle: false,
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
        ),
        textTheme: GoogleFonts.interTextTheme(
          Theme.of(context).textTheme,
        ),
      ),
      home: const SplashPage(),
    );
  }
}
