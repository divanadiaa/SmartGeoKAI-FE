import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/asset_provider.dart';
import 'providers/profile_provider.dart';
import 'screens/splash_screen.dart';

class SmartGeoKaiApp extends StatelessWidget {
  const SmartGeoKaiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => AssetProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'SmartGeoKAI',
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}