import 'dart:convert';
import 'dart:typed_data';

import 'package:basic_utils/basic_utils.dart' show CryptoUtils;
import 'package:cryptography/cryptography.dart' as crypt;
import 'package:pointycastle/export.dart' as pc;

import '../models/decrypted_message.dart';
import '../models/message.dart';
import '../models/profile.dart';

class CryptoService {
  final crypt.AesGcm _aes = crypt.AesGcm.with256bits();

  Future<String> decryptPrivateKey({
    required UserProfile profile,
    required String password,
  }) async {
    final encryptedKey = base64Decode(profile.encryptedPrivateKey);
    final salt = base64Decode(profile.privateKeySalt);
    final nonce = base64Decode(profile.privateKeyNonce);
    final derived = await _deriveKey(
      password,
      salt,
      profile.privateKeyIterations,
    );
    final decrypted = await _decryptAes(derived, nonce, encryptedKey);
    return utf8.decode(decrypted);
  }

  pc.RSAPrivateKey parsePrivateKey(String pem) {
    return CryptoUtils.rsaPrivateKeyFromPem(pem);
  }

  Future<DecryptedMessage> decryptMessage({
    required MessageModel message,
    required pc.RSAPrivateKey privateKey,
  }) async {
    final symmetricKey = _decryptSymmetricKey(
      base64Decode(message.encryptedSymmetricKey),
      privateKey,
    );

    String? body;
    if (message.encryptedMessage.isNotEmpty &&
        message.messageNonce.isNotEmpty) {
      final plaintext = await _decryptAes(
        symmetricKey,
        base64Decode(message.messageNonce),
        base64Decode(message.encryptedMessage),
      );
      body = utf8.decode(plaintext);
    }

    Uint8List? attachmentData;
    if (message.hasAttachment && message.encryptedAttachment.isNotEmpty) {
      attachmentData = await _decryptAes(
        symmetricKey,
        base64Decode(message.attachmentNonce),
        base64Decode(message.encryptedAttachment),
      );
    }

    return DecryptedMessage(
      body: body,
      attachmentData: attachmentData,
      attachmentName:
          message.attachmentName.isEmpty ? null : message.attachmentName,
      attachmentMime:
          message.attachmentMime.isEmpty ? null : message.attachmentMime,
    );
  }

  Future<Uint8List> _deriveKey(
    String password,
    Uint8List salt,
    int iterations,
  ) async {
    final pbkdf2 = crypt.Pbkdf2(
      macAlgorithm: crypt.Hmac.sha256(),
      iterations: iterations,
      bits: 256,
    );
    final secretKey = await pbkdf2.deriveKey(
      secretKey: crypt.SecretKey(utf8.encode(password)),
      nonce: salt,
    );
    final bytes = await secretKey.extractBytes();
    return Uint8List.fromList(bytes);
  }

  Future<Uint8List> _decryptAes(
    Uint8List keyBytes,
    Uint8List nonce,
    Uint8List cipherAndTag,
  ) async {
    const macLength = 16;
    final cipherLength = cipherAndTag.length - macLength;
    final cipherText = cipherAndTag.sublist(0, cipherLength);
    final macBytes = cipherAndTag.sublist(cipherLength);
    final mac = crypt.Mac(macBytes);
    final box = crypt.SecretBox(cipherText, nonce: nonce, mac: mac);
    final secretKey = crypt.SecretKey(keyBytes);
    final plain = await _aes.decrypt(box, secretKey: secretKey);
    return Uint8List.fromList(plain);
  }

  Uint8List _decryptSymmetricKey(
    Uint8List encryptedKey,
    pc.RSAPrivateKey privateKey,
  ) {
    final engine = pc.OAEPEncoding.withSHA256(pc.RSAEngine());
    engine.init(false, pc.PrivateKeyParameter<pc.RSAPrivateKey>(privateKey));
    final decrypted = engine.process(encryptedKey);
    return Uint8List.fromList(decrypted);
  }
}
