import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'presentation/screens/shell/main_shell.dart';

class NovaWalletApp extends StatelessWidget {
  const NovaWalletApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nova Wallet',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const MainShell(),
    );
  }
}
