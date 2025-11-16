import '../models/message.dart';
import '../models/user.dart';
import 'api_client.dart';

class ChatRepository {
  ChatRepository({required this.apiClient});

  final ApiClient apiClient;

  Future<List<UserSummary>> fetchUsers(String token) async {
    final response = await apiClient.get('/users/', token: token);
    final data = response['data'] as List<dynamic>? ?? [];
    return data
        .cast<Map<String, dynamic>>()
        .map(
          (entry) =>
              UserSummary.fromJson(entry['user'] as Map<String, dynamic>),
        )
        .toList();
  }

  Future<List<MessageModel>> fetchMessages(
    String token,
    MessageDirection direction,
  ) async {
    final response = await apiClient.get(
      '/messages/',
      token: token,
      query: {'direction': direction.name},
    );
    final data = response['data'] as List<dynamic>? ?? [];
    return data
        .cast<Map<String, dynamic>>()
        .map(MessageModel.fromJson)
        .toList();
  }

  Future<MessageModel> sendMessage({
    required String token,
    required String recipient,
    String? message,
    String? attachmentName,
    String? attachmentMime,
    String? attachmentData,
  }) async {
    final body = {
      'recipient': recipient,
      if (message != null && message.isNotEmpty) 'message': message,
      if (attachmentName != null && attachmentName.isNotEmpty)
        'attachment_name': attachmentName,
      if (attachmentMime != null && attachmentMime.isNotEmpty)
        'attachment_mime': attachmentMime,
      if (attachmentData != null && attachmentData.isNotEmpty)
        'attachment_data': attachmentData,
    };
    final response = await apiClient.post(
      '/messages/send/',
      body,
      token: token,
    );
    return MessageModel.fromJson(response);
  }
}
