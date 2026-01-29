import 'dart:io';
import 'package:flutter/foundation.dart';

class ApiConstants {
  // -------------------------------------------------------------------------
  // TODO: Change this IP if you are testing on a real device on the same network
  // Example: static const String _localNetworkIp = '192.168.1.45';
  // -------------------------------------------------------------------------
  static const String _localNetworkIp = 'localhost';

  static String get baseUrl {
    if (kReleaseMode) {
      return 'https://api.yourapp.com/';
    }

    // Android Emulator requires 10.0.2.2 to access host localhost
    if (!kIsWeb && Platform.isAndroid && _localNetworkIp == 'localhost') {
      return 'http://10.0.2.2:5156/';
    }

    return 'http://$_localNetworkIp:5156/';
  }

  // Endpoints
  static const String login = 'api/Authentication/login';
  static const String register = 'api/Authentication/register';
  static const String chatWithAi = 'api/Chat/ChatWithAi';
  static const String chatHistory =
      'api/ChatHistory/GetAllChatHistoryWithPagination';
  static const String aiProfile = 'api/User/ai-profile';
  static const String documentation = 'api/Documentation';
}
