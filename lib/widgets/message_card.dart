import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/message.dart';

class MessageCard extends StatelessWidget {
  const MessageCard({
    super.key,
    required this.message,
    required this.direction,
    required this.onTap,
  });

  final MessageModel message;
  final MessageDirection direction;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat.Hm();
    final subtitle =
        direction == MessageDirection.inbox
            ? 'From ${message.sender.username}'
            : 'To ${message.recipient.username}';
    return Card(
      child: ListTile(
        onTap: onTap,
        title: Text(
          message.encryptedMessage.isNotEmpty
              ? 'Encrypted message'
              : 'Attachment only',
        ),
        subtitle: Text('$subtitle • ${formatter.format(message.sentAt)}'),
        trailing: Icon(
          direction == MessageDirection.inbox ? Icons.mail : Icons.send,
        ),
      ),
    );
  }
}
