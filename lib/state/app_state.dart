import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:pointycastle/export.dart' as pc;

import '../config/app_config.dart';
import '../models/auth_session.dart';
import '../models/decrypted_message.dart';
import '../models/message.dart';
import '../models/user.dart';
import '../services/api_client.dart';
import '../services/auth_repository.dart';
import '../services/chat_repository.dart';
import '../services/crypto_service.dart';
import '../services/storage_service.dart';

class AppState extends ChangeNotifier {
  AppState({required this.storageService, required this.cryptoService});

  final StorageService storageService;
  final CryptoService cryptoService;

  bool initializing = true;
  bool authenticating = false;
  bool sendingMessage = false;
  bool loadingMessages = false;

  String apiBaseUrl = AppConfig.defaultApiBaseUrl;
  String? lastUsername;
  AuthSession? _session;
  pc.RSAPrivateKey? _privateKey;

  List<MessageModel> inbox = [];
  List<MessageModel> sent = [];
  List<UserSummary> contacts = [];

  bool get isAuthenticated => _session != null;
  AuthSession? get session => _session;

  Future<void> initialize() async {
    apiBaseUrl =
        await storageService.loadBaseUrl() ?? AppConfig.defaultApiBaseUrl;
    lastUsername = await storageService.loadLastUsername();
    initializing = false;
    notifyListeners();
  }

  void updateBaseUrl(String url) {
    apiBaseUrl = url.trim().isEmpty ? AppConfig.defaultApiBaseUrl : url.trim();
    storageService.saveBaseUrl(apiBaseUrl);
    notifyListeners();
  }

  Future<bool> register(String username, String password) async {
    return _authenticate(
      username: username,
      password: password,
      action: (repo) => repo.register(username: username, password: password),
    );
  }

  Future<bool> login(String username, String password) async {
    return _authenticate(
      username: username,
      password: password,
      action: (repo) => repo.login(username: username, password: password),
    );
  }

  Future<void> logout() async {
    if (_session == null) {
      return;
    }
    try {
      final repo = AuthRepository(apiClient: _client());
      await repo.logout(_session!.token);
    } catch (_) {
      // Ignore logout failures.
    } finally {
      _session = null;
      _privateKey = null;
      inbox = [];
      sent = [];
      contacts = [];
      notifyListeners();
    }
  }

  Future<void> refreshMessages() async {
    if (_session == null) return;
    loadingMessages = true;
    notifyListeners();
    try {
      final repo = ChatRepository(apiClient: _client());
      final results = await Future.wait([
        repo.fetchMessages(_session!.token, MessageDirection.inbox),
        repo.fetchMessages(_session!.token, MessageDirection.sent),
      ]);
      inbox = results[0];
      sent = results[1];
      contacts = await repo.fetchUsers(_session!.token);
    } finally {
      loadingMessages = false;
      notifyListeners();
    }
  }

  Future<void> sendMessage({
    required String recipient,
    String? message,
    String? attachmentName,
    String? attachmentMime,
    Uint8List? attachmentBytes,
  }) async {
    if (_session == null) throw Exception('Not authenticated');
    sendingMessage = true;
    notifyListeners();
    try {
      final repo = ChatRepository(apiClient: _client());
      final attachmentData =
          attachmentBytes != null ? base64Encode(attachmentBytes) : null;
      final created = await repo.sendMessage(
        token: _session!.token,
        recipient: recipient,
        message: message,
        attachmentName: attachmentName,
        attachmentMime: attachmentMime,
        attachmentData: attachmentData,
      );
      sent = [created, ...sent];
    } finally {
      sendingMessage = false;
      notifyListeners();
    }
  }

  Future<DecryptedMessage> decryptMessage(MessageModel message) async {
    if (_privateKey == null) {
      throw StateError('Missing private key. Log in again.');
    }
    return cryptoService.decryptMessage(
      message: message,
      privateKey: _privateKey!,
    );
  }

  Future<bool> _authenticate({
    required String username,
    required String password,
    required Future<AuthSession> Function(AuthRepository) action,
  }) async {
    authenticating = true;
    notifyListeners();
    try {
      final repo = AuthRepository(apiClient: _client());
      final result = await action(repo);
      final privateKeyPem = await cryptoService.decryptPrivateKey(
        profile: result.profile,
        password: password,
      );
      _privateKey = cryptoService.parsePrivateKey(privateKeyPem);
      _session = result;
      await storageService.saveBaseUrl(apiBaseUrl);
      await storageService.saveLastUsername(username);
      await refreshMessages();
      return true;
    } finally {
      authenticating = false;
      notifyListeners();
    }
  }

  ApiClient _client() => ApiClient(baseUrl: apiBaseUrl);
}
