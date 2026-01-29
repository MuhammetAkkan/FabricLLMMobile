// Documentation Models

class DocumentationDto {
  final int id;
  final String title;
  final String content;
  final DateTime createdAt;
  final int createdByUserId;
  final String createdByUserName;
  final int? updatedByUserId;
  final String? updatedByUserName;

  DocumentationDto({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.createdByUserId,
    required this.createdByUserName,
    this.updatedByUserId,
    this.updatedByUserName,
  });

  factory DocumentationDto.fromJson(Map<String, dynamic> json) {
    return DocumentationDto(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      createdAt: DateTime.parse(json['createdAt']),
      createdByUserId: json['createdByUserId'],
      createdByUserName: json['createdByUserName'],
      updatedByUserId: json['updatedByUserId'],
      updatedByUserName: json['updatedByUserName'],
    );
  }
}

class CreateDocumentationRequest {
  final String title;
  final String content;

  CreateDocumentationRequest({required this.title, required this.content});

  Map<String, dynamic> toJson() {
    return {'title': title, 'content': content};
  }
}

class UpdateDocumentationRequest {
  final int id;
  final String? title;
  final String? content;

  UpdateDocumentationRequest({required this.id, this.title, this.content});

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (title != null) 'title': title,
      if (content != null) 'content': content,
    };
  }
}

class SuccessCreatedResponse {
  final int id;
  final String message;

  SuccessCreatedResponse({required this.id, required this.message});

  factory SuccessCreatedResponse.fromJson(Map<String, dynamic> json) {
    return SuccessCreatedResponse(id: json['id'], message: json['message']);
  }
}
