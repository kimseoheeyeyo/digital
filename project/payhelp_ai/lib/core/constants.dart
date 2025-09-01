// lib/core/constants.dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConstants {
  static final String baseApiUrl = dotenv.env['BASE_API_URL'] ?? '';
  static final String gptApiKey = dotenv.env['GPT_API_KEY'] ?? '';
  static final String geminiApiKey = dotenv.env['GEMINI_API_KEY'] ?? '';

  static const String gptChatPath = '/gpt_chat';
  static const String gptChatPath2 = '/gpt_wage';
  static const String generateDocumentPath = '/generate_from_gemini';
  static const String listDocumentsPath = '/list_documents';
}
