// User AI Profile Models

class UpdateAiProfileRequest {
  final String newSystemInstruction;

  UpdateAiProfileRequest({required this.newSystemInstruction});

  Map<String, dynamic> toJson() {
    return {'newSystemInstruction': newSystemInstruction};
  }
}
