import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/repositories/mock_wallet_repository.dart';
import 'presentation/state/wallet_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
  runApp(
    ChangeNotifierProvider(
      create: (_) => WalletProvider(MockWalletRepository())..load(),
      child: const NovaWalletApp(),
    ),
  );
}
