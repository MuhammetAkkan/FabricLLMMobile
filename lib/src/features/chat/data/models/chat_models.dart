// Chat Models

class ChatHistoryDto {
  final int id;
  final int userId;
  final String userMessage;
  final String aiResponse;
  final DateTime createdAt;

  ChatHistoryDto({
    required this.id,
    required this.userId,
    required this.userMessage,
    required this.aiResponse,
    required this.createdAt,
  });

  factory ChatHistoryDto.fromJson(Map<String, dynamic> json) {
    return ChatHistoryDto(
      id: json['id'],
      userId: json['userId'],
      userMessage: json['userMessage'],
      aiResponse: json['aiResponse'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

class ChatWithAiRequest {
  final String userMessage;

  ChatWithAiRequest({required this.userMessage});

  Map<String, dynamic> toJson() {
    return {'userMessage': userMessage};
  }
}
