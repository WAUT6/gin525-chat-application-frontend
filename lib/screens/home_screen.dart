import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/decrypted_message.dart';
import '../models/message.dart';
import '../models/user.dart';
import '../state/app_state.dart';
import '../widgets/message_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Hello, ${state.session?.user.username ?? ''}'),
          bottom: const TabBar(
            tabs: [Tab(text: 'Messages'), Tab(text: 'Compose')],
          ),
          actions: [
            IconButton(
              onPressed: state.loadingMessages ? null : state.refreshMessages,
              icon: const Icon(Icons.refresh),
              tooltip: 'Refresh',
            ),
            IconButton(
              onPressed: state.logout,
              icon: const Icon(Icons.logout),
              tooltip: 'Logout',
            ),
          ],
        ),
        body: const TabBarView(children: [MessagesTab(), ComposeTab()]),
      ),
    );
  }
}

class MessagesTab extends StatefulWidget {
  const MessagesTab({super.key});

  @override
  State<MessagesTab> createState() => _MessagesTabState();
}

class _MessagesTabState extends State<MessagesTab> {
  MessageDirection direction = MessageDirection.inbox;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final messages =
        direction == MessageDirection.inbox ? state.inbox : state.sent;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: SegmentedButton<MessageDirection>(
            segments: const [
              ButtonSegment(
                value: MessageDirection.inbox,
                label: Text('Inbox'),
              ),
              ButtonSegment(value: MessageDirection.sent, label: Text('Sent')),
            ],
            selected: {direction},
            onSelectionChanged:
                (value) => setState(() => direction = value.first),
          ),
        ),
        Expanded(
          child:
              state.loadingMessages
                  ? const Center(child: CircularProgressIndicator())
                  : messages.isEmpty
                  ? const Center(child: Text('No messages yet'))
                  : ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    itemBuilder: (context, index) {
                      final message = messages[index];
                      return MessageCard(
                        message: message,
                        direction: direction,
                        onTap: () => _decryptAndShow(context, message),
                      );
                    },
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemCount: messages.length,
                  ),
        ),
      ],
    );
  }

  Future<void> _decryptAndShow(
    BuildContext context,
    MessageModel message,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final appState = context.read<AppState>();
    final sheetContext = context;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    try {
      final decrypted = await appState.decryptMessage(message);
      navigator.pop();
      if (!sheetContext.mounted) return;
      await showModalBottomSheet<void>(
        context: sheetContext,
        isScrollControlled: true,
        builder: (_) => _DecryptedSheet(message: message, decrypted: decrypted),
      );
    } catch (error) {
      navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text('Decrypt failed: $error')));
    }
  }
}

class ComposeTab extends StatefulWidget {
  const ComposeTab({super.key});

  @override
  State<ComposeTab> createState() => _ComposeTabState();
}

class _ComposeTabState extends State<ComposeTab> {
  final _formKey = GlobalKey<FormState>();
  UserSummary? _selected;
  final TextEditingController _messageController = TextEditingController();
  PlatformFile? _attachment;
  bool _sending = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final contacts = state.contacts;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<UserSummary>(
              decoration: const InputDecoration(labelText: 'Recipient'),
              value: _selected,
              items:
                  contacts
                      .map(
                        (user) => DropdownMenuItem(
                          value: user,
                          child: Text(user.username),
                        ),
                      )
                      .toList(),
              onChanged: (value) => setState(() => _selected = value),
              validator: (value) => value == null ? 'Select a recipient' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _messageController,
              decoration: const InputDecoration(
                labelText: 'Message',
                alignLabelWithHint: true,
              ),
              maxLines: 6,
            ),
            const SizedBox(height: 12),
            if (_attachment != null)
              ListTile(
                leading: const Icon(Icons.attachment),
                title: Text(_attachment!.name),
                subtitle: Text('${_attachment!.bytes?.length ?? 0} bytes'),
                trailing: IconButton(
                  onPressed: () => setState(() => _attachment = null),
                  icon: const Icon(Icons.close),
                ),
              ),
            OutlinedButton.icon(
              onPressed: _pickAttachment,
              icon: const Icon(Icons.attach_file),
              label: const Text('Select attachment (optional)'),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _sending ? null : () => _send(context),
              icon:
                  _sending
                      ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                      : const Icon(Icons.send),
              label: const Text('Send secure message'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAttachment() async {
    final result = await FilePicker.platform.pickFiles(withData: true);
    if (result != null && result.files.isNotEmpty) {
      setState(() => _attachment = result.files.single);
    }
  }

  Future<void> _send(BuildContext context) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    if (_messageController.text.trim().isEmpty && _attachment == null) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Enter a message or add an attachment.')),
      );
      return;
    }
    final appState = context.read<AppState>();
    setState(() => _sending = true);
    try {
      await appState.sendMessage(
        recipient: _selected!.username,
        message:
            _messageController.text.trim().isEmpty
                ? null
                : _messageController.text.trim(),
        attachmentName: _attachment?.name,
        attachmentMime: _attachment?.extension ?? 'application/octet-stream',
        attachmentBytes:
            _attachment?.bytes == null
                ? null
                : Uint8List.fromList(_attachment!.bytes!),
      );
      if (!mounted) return;
      _messageController.clear();
      setState(() => _attachment = null);
      messenger.showSnackBar(const SnackBar(content: Text('Message sent')));
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text('Send failed: $error')));
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }
}

class _DecryptedSheet extends StatelessWidget {
  const _DecryptedSheet({required this.message, required this.decrypted});

  final MessageModel message;
  final DecryptedMessage decrypted;

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat.yMMMd().add_jm();
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Message #${message.id}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            Text('Sent ${formatter.format(message.sentAt)}'),
            const SizedBox(height: 12),
            if (decrypted.body != null && decrypted.body!.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SelectableText(decrypted.body!),
              )
            else
              const Text('No message body provided.'),
            const SizedBox(height: 16),
            if (decrypted.hasAttachment)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Attachment: ${decrypted.attachmentName ?? 'unnamed'}'),
                  Text('MIME: ${decrypted.attachmentMime ?? 'unknown'}'),
                  Text('Bytes: ${decrypted.attachmentData!.length}'),
                  const SizedBox(height: 8),
                  SelectableText(
                    base64Encode(decrypted.attachmentData!),
                    maxLines: 6,
                  ),
                ],
              )
            else
              const Text('No attachment'),
          ],
        ),
      ),
    );
  }
}
