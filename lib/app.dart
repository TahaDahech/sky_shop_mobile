import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'config/theme_config.dart';
import 'screens/home/home_screen.dart';

class SkyShopApp extends StatelessWidget {
  const SkyShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Sky Shop',
        theme: buildLightTheme(),
        home: const HomeScreen(),
      ),
    );
  }
}

