class UserProfile {
  const UserProfile({
    required this.publicKey,
    required this.encryptedPrivateKey,
    required this.privateKeyNonce,
    required this.privateKeySalt,
    required this.privateKeyIterations,
  });

  final String publicKey;
  final String encryptedPrivateKey;
  final String privateKeyNonce;
  final String privateKeySalt;
  final int privateKeyIterations;

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      publicKey: json['public_key'] as String,
      encryptedPrivateKey: json['encrypted_private_key'] as String,
      privateKeyNonce: json['private_key_nonce'] as String,
      privateKeySalt: json['private_key_salt'] as String,
      privateKeyIterations: json['private_key_iterations'] as int,
    );
  }

  Map<String, dynamic> toJson() => {
    'public_key': publicKey,
    'encrypted_private_key': encryptedPrivateKey,
    'private_key_nonce': privateKeyNonce,
    'private_key_salt': privateKeySalt,
    'private_key_iterations': privateKeyIterations,
  };
}
