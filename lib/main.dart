import 'package:flutter/material.dart';

import 'screens/menu_screen.dart';
import 'theme.dart';

void main() {
  runApp(const ParkirSopanApp());
}

class ParkirSopanApp extends StatelessWidget {
  const ParkirSopanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Parkir Sopan',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const MenuScreen(),
    );
  }
}
