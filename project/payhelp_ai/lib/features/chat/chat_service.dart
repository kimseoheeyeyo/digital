// lib/features/chat/chat_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:payhelp_ai/core/constants.dart';
import 'package:payhelp_ai/utils/lang_utils.dart'; // 언어 코드 → 이름 변환 유틸 추가

class ChatService {
  /// GPT 상담 (일반 대화 + intent 추출)
  static Future<Map<String, dynamic>> askGpt(String message) async {
    final url = Uri.parse('${AppConstants.baseApiUrl}/gpt');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'message': message}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('GPT 상담 실패: ${response.statusCode}');
    }
  }

  /// 진정서 작성 의향 판단
  static Future<bool> isPositiveReply(String message, String langCode) async {
    final url = Uri.parse('${AppConstants.baseApiUrl}/gpt_check_yes');

    // 언어 코드 → 언어 이름으로 변환
    final langName = LangUtils.getLanguageName(langCode);

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'message': message, 'lang': langName}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['yes'] == true;
    } else {
      throw Exception('긍정 여부 판단 실패: ${response.statusCode}');
    }
  }

  /// 진정서 작성 제안 문구 다국어 번역
  static Future<String> getLocalizedPetitionPrompt(String langCode) async {
    final url = Uri.parse('${AppConstants.baseApiUrl}/translate_prompt');

    final langName = LangUtils.getLanguageName(langCode);

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'lang': langName}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['translated'];
    } else {
      throw Exception('번역 실패: ${response.statusCode}');
    }
  }

  /// 진정서 생성 완료 문구 다국어 번역
  static Future<String> getSuccessMessageTranslated(String langCode) async {
    final url = Uri.parse('${AppConstants.baseApiUrl}/translate_success');

    final langName = LangUtils.getLanguageName(langCode);

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'lang': langName}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['translated'];
    } else {
      throw Exception('완료 메시지 번역 실패: ${response.statusCode}');
    }
  }
}
