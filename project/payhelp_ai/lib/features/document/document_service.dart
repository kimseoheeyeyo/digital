// lib/features/document/document_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:payhelp_ai/core/constants.dart';

// 문서 정보를 위한 모델
class DocumentInfo {
  final String name;
  final String type;
  final String createdAt;
  final String url;

  DocumentInfo({
    required this.name,
    required this.type,
    required this.createdAt,
    required this.url,
  });

  factory DocumentInfo.fromJson(Map<String, dynamic> json) {
    return DocumentInfo(
      name: json['name'],
      type: json['type'],
      createdAt: json['createdAt'],
      url: json['url'],
    );
  }
}

// 진정서 생성/응답 모델 (Gemini API 응답과 매핑)
class PetitionGenerationResponse {
  final String? pdfLink;
  final String? hwpLink;
  final Map<String, String>? questions; // 질문 맵
  final String status; // "complete", "incomplete", "failed"
  final String? message;
  final List<String>? missingFields; // 누락된 필드 목록
  final Map<String, dynamic>? jsonContent; // Gemini가 채운 JSON 데이터 전체

  PetitionGenerationResponse({
    this.pdfLink,
    this.hwpLink,
    this.questions,
    required this.status,
    this.message,
    this.missingFields,
    this.jsonContent,
  });

  factory PetitionGenerationResponse.fromJson(Map<String, dynamic> json) {
    return PetitionGenerationResponse(
      pdfLink: json['pdf_link'],
      hwpLink: json['hwp_link'],
      questions: json['questions'] != null
          ? Map<String, String>.from(json['questions'])
          : null,
      status: json['status'] ?? 'failed', // status 필드가 항상 있도록 기본값 설정
      message: json['message'],
      missingFields: json['missing_fields'] != null
          ? List<String>.from(json['missing_fields'])
          : null,
      jsonContent: json['json'] != null // 'json' 필드 파싱
          ? Map<String, dynamic>.from(json['json'])
          : null,
    );
  }
}

// 모든 문서 관련 서비스 로직을 이 클래스에서 관리
class DocumentService {
  // 진정서 자동 생성/질문 요청 (POST) - 이전 document_chat_service.dart의 processUserMessage 기능 포함
  static Future<PetitionGenerationResponse> generatePetitionDocument(
      String userMessage, String lang, Map<String, dynamic> currentJsonContent) async {
    final requestData = {
      "message": userMessage,
      "lang": lang,
      "current_json": currentJsonContent, // 현재까지 누적된 JSON 데이터 전송
    };

    final url = Uri.parse('${AppConstants.baseApiUrl}/generate_from_gpt');
    final headers = {'Content-Type': 'application/json'};

    try {
      final response = await http.post(
        url,
        headers: headers,
        body: jsonEncode(requestData),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        return PetitionGenerationResponse.fromJson(data);
      } else {
        throw Exception("문서 생성 요청 실패: ${response.statusCode} - ${response.body}");
      }
    } catch (e) {
      print("API 호출 중 오류 발생: $e");
      rethrow; // 에러를 다시 던져서 상위 호출자에게 알림
    }
  }

  // 문서 목록 조회 요청 (GET) - 기존 DocumentService의 기능 유지
  static Future<List<DocumentInfo>> fetchDocuments() async {
    final url = Uri.parse('${AppConstants.baseApiUrl}${AppConstants.listDocumentsPath}');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => DocumentInfo.fromJson(json)).toList();
    } else {
      throw Exception('문서 목록 불러오기 실패');
    }
  }
}