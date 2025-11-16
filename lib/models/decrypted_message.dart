import 'dart:typed_data';

class DecryptedMessage {
  const DecryptedMessage({
    this.body,
    this.attachmentData,
    this.attachmentName,
    this.attachmentMime,
  });

  final String? body;
  final Uint8List? attachmentData;
  final String? attachmentName;
  final String? attachmentMime;

  bool get hasAttachment =>
      attachmentData != null && attachmentData!.isNotEmpty;
}
