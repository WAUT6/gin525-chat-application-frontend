import 'user.dart';

enum MessageDirection { inbox, sent }

class MessageModel {
  const MessageModel({
    required this.id,
    required this.sender,
    required this.recipient,
    required this.encryptedMessage,
    required this.encryptedAttachment,
    required this.attachmentName,
    required this.attachmentMime,
    required this.encryptedSymmetricKey,
    required this.messageNonce,
    required this.attachmentNonce,
    required this.sentAt,
    required this.hasAttachment,
  });

  final int id;
  final UserSummary sender;
  final UserSummary recipient;
  final String encryptedMessage;
  final String encryptedAttachment;
  final String attachmentName;
  final String attachmentMime;
  final String encryptedSymmetricKey;
  final String messageNonce;
  final String attachmentNonce;
  final DateTime sentAt;
  final bool hasAttachment;

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'] as int,
      sender: UserSummary.fromJson(json['sender'] as Map<String, dynamic>),
      recipient: UserSummary.fromJson(
        json['recipient'] as Map<String, dynamic>,
      ),
      encryptedMessage: json['encrypted_message'] as String,
      encryptedAttachment: json['encrypted_attachment'] as String,
      attachmentName: json['attachment_name'] as String,
      attachmentMime: json['attachment_mime'] as String,
      encryptedSymmetricKey: json['encrypted_symmetric_key'] as String,
      messageNonce: json['message_nonce'] as String,
      attachmentNonce: json['attachment_nonce'] as String,
      hasAttachment:
          json['has_attachment'] as bool? ??
          (json['encrypted_attachment'] as String).isNotEmpty,
      sentAt: DateTime.parse(json['sent_at'] as String).toLocal(),
    );
  }
}
