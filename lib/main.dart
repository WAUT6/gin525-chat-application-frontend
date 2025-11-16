import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'services/crypto_service.dart';
import 'services/storage_service.dart';
import 'state/app_state.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = StorageService();
  final crypto = CryptoService();
  runApp(
    ChangeNotifierProvider(
      create:
          (_) =>
              AppState(storageService: storage, cryptoService: crypto)
                ..initialize(),
      child: const SecureChatApp(),
    ),
  );
}
