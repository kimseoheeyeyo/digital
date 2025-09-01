import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:payhelp_ai/core/constants.dart'; // API 경로 관리 상수
import 'package:payhelp_ai/features/chat/lang_service.dart'; // ✅ 언어 상태 사용
import 'package:payhelp_ai/utils/translated_ko.dart';

import '../utils/json_utils.dart';
import '../utils/translatedKoPart1.dart';
import '../utils/translatedKoPart2.dart'; // 여기서 flattenedKo import

// API 통신 로직 관리 클래스
class ApiService {
  // GPT 일반 상담 API
  static Future<String> askGpt(String userMessage) async {
    final url = Uri.parse('${AppConstants.baseApiUrl}${AppConstants.gptChatPath}');

    try {
      final response = await http
          .post(
        url,
        headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'message': userMessage,
            'lang': LangService.lang, // ✅ 현재 선택된 언어 추가!
          }),
      )
          .timeout(const Duration(seconds: 10)); // ⏱ 타임아웃 적용

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['response']; // GPT 응답 메시지만 반환
      } else {
        throw Exception('GPT 서버 오류: ${response.statusCode}');
      }
    // } on TimeoutException {
    //   throw Exception('요청 시간이 초과되었습니다. 다시 시도해주세요.');
    } catch (e) {
      throw Exception('GPT API 호출 실패: $e');
    }
  }

  static Future<String> askWageGpt(String userMessage) async {
    final url = Uri.parse('${AppConstants.baseApiUrl}${AppConstants.gptChatPath2}');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'message': userMessage,
          'lang': LangService.lang, // ✅ 반드시 필요!
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['reply'];
      } else {
        throw Exception('임금 GPT 서버 오류: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('임금 GPT API 호출 실패: $e');
    }
  }



  // -------------------------------------------- 최승희 파트 --------------------------------------------
  // 진정서 생성 (Gemini 연동) + 상태, 링크, 질문까지 통합 처리
  static Future<Map<String, dynamic>> generateDocument(Map<String, dynamic> requestData) async {
    final url = Uri.parse('${AppConstants.baseApiUrl}${AppConstants.generateDocumentPath}');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({requestData}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));

        // 🟢 전체 응답 그대로 반환 (status, pdf_link, hwp_link, questions 등)
        return data;
      } else {
        throw Exception('문서 생성 실패: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('문서 생성 API 호출 실패: $e');
    }
  }

  // //Gemini 기반 다국어 번역 API 호출
  // static Future<Map<String, String>> translateTexts(Map<String, String> koTexts) async {
  //   final url = Uri.parse('${AppConstants.baseApiUrl}/translate_texts');
  //
  //   try {
  //     final response = await http.post(
  //       url,
  //       headers: {'Content-Type': 'application/json'},
  //       body: jsonEncode({
  //         'texts': koTexts,
  //         'target_lang': LangService.lang,
  //       }),
  //     );
  //
  //     if (response.statusCode == 200) {
  //       final data = jsonDecode(utf8.decode(response.bodyBytes));
  //       if (data['status'] == 'success') {
  //         return Map<String, String>.from(data['translated']);
  //       } else {
  //         throw Exception("번역 실패: ${data['error'] ?? 'Unknown error'}");
  //       }
  //     } else {
  //       throw Exception('번역 API 오류: ${response.statusCode}');
  //     }
  //   } catch (e) {
  //     throw Exception('Gemini 번역 API 호출 실패: $e');
  //   }
  // }
  //
  // // flattenedKo 전체 번역 호출 (예시 함수)
  // static Future<Map<String, String>> translateAllKoTexts() async {
  //   return await translateTexts(flattenedKo); // 번역 API에 전체 텍스트 전달
  // }

  // // Gemini 기반 다국어 번역 API 호출
  // static Future<Map<String, String>> translateChunk(Map<String, String> chunk, String langCode) async {
  //   final url = Uri.parse('${AppConstants.baseApiUrl}/translate_texts');
  //
  //   final response = await http.post(
  //     url,
  //     headers: {'Content-Type': 'application/json'},
  //     body: jsonEncode({
  //       'texts': chunk,
  //       'target_lang': langCode,
  //     }),
  //   );
  //
  //   if (response.statusCode == 200) {
  //     final data = jsonDecode(utf8.decode(response.bodyBytes));
  //     if (data['status'] == 'success') {
  //       return Map<String, String>.from(data['translated']);
  //     } else {
  //       throw Exception("번역 실패: ${data['error'] ?? 'Unknown error'}");
  //     }
  //   } else {
  //     throw Exception('번역 API 오류: ${response.statusCode}');
  //   }
  // }
  //
  //
  // static Future<Map<String, String>> translateAllKoTexts() async {
  //   final langCode = LangService.lang;
  //   final chunks = splitJsonChunks(flattenedKo, 60); // 60개씩 나눔 → 대략 3개 청크 예상
  //   List<Map<String, String>> allResults = [];
  //
  //   for (final chunk in chunks) {
  //     final translatedChunk = await translateChunk(chunk, langCode);
  //     allResults.add(translatedChunk);
  //   }
  //
  //   final merged = <String, String>{};
  //   for (final chunk in allResults) {
  //     merged.addAll(chunk);
  //   }
  //
  //   return merged;
  // }
  // 🔹 Part1 번역 호출
  static Future<Map<String, String>> translatePart1(String lang) async {
    final url = Uri.parse('${AppConstants.baseApiUrl}/translate_texts_1');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'texts': flattenedKoPart1,
        'target_lang': lang,
      }),
    );

    final data = jsonDecode(utf8.decode(response.bodyBytes));
    if (response.statusCode == 200 && data['status'] == 'success') {
      return Map<String, String>.from(data['translated']);
    } else {
      throw Exception("Part1 번역 실패: ${data['message'] ?? 'Unknown error'}");
    }
  }

  // 🔹 Part2 번역 호출
  static Future<Map<String, String>> translatePart2(String lang) async {
    final url = Uri.parse('${AppConstants.baseApiUrl}/translate_texts_2');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'texts': flattenedKoPart2,
        'target_lang': lang,
      }),
    );

    final data = jsonDecode(utf8.decode(response.bodyBytes));
    if (response.statusCode == 200 && data['status'] == 'success') {
      return Map<String, String>.from(data['translated']);
    } else {
      throw Exception("Part2 번역 실패: ${data['message'] ?? 'Unknown error'}");
    }
  }

  // 🔸 전체 번역 호출 (두 API)
  static Future<Map<String, String>> translateAllKoTexts() async {
    print("🌐 translateAllKoTexts() 시작");
    final lang = LangService.lang;

    // 병렬 호출
    final results = await Future.wait([
      translatePart1(lang),
      translatePart2(lang),
    ]);

    // 결과 병합
    final merged = <String, String>{};
    for (final r in results) {
      merged.addAll(r);
    }

    print("✅ 전체 번역 완료: ${merged.length}개 항목");
    return merged;
  }
}



