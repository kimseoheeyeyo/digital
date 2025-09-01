// // lib/features/document/document_chat_service.dart
//
// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:payhelp_ai/core/constants.dart';
//
// // Gemini API 응답을 위한 응답 모델 정의 (DocumentService의 PetitionGenerationResponse와 유사)
// class ChatCompletionResponse {
//   final String? pdfLink;
//   final String? hwpLink;
//   final Map<String, String>? questions; // 질문 맵
//   final String status; // "complete", "incomplete", "failed"
//   final String? message;
//   final List<String>? missingFields; // 누락된 필드 목록
//   final Map<String, dynamic>? jsonContent; // Gemini가 채운 JSON 데이터 전체
//
//   ChatCompletionResponse({
//     this.pdfLink,
//     this.hwpLink,
//     this.questions,
//     required this.status,
//     this.message,
//     this.missingFields,
//     this.jsonContent,
//   });
//
//   factory ChatCompletionResponse.fromJson(Map<String, dynamic> json) {
//     return ChatCompletionResponse(
//       pdfLink: json['pdf_link'],
//       hwpLink: json['hwp_link'],
//       questions: json['questions'] != null
//           ? Map<String, String>.from(json['questions'])
//           : null,
//       status: json['status'] ?? 'failed', // status 필드가 항상 있도록 기본값 설정
//       message: json['message'],
//       missingFields: json['missing_fields'] != null
//           ? List<String>.from(json['missing_fields'])
//           : null,
//       jsonContent: json['json'] != null // 'json' 필드 파싱
//           ? Map<String, dynamic>.from(json['json'])
//           : null,
//     );
//   }
// }
//
//
// class DocumentChatService {
//   // collectedAnswers와 missingFields는 이제 ChatPage에서 직접 관리하므로 여기서는 필요 없습니다.
//   // static Map<String, dynamic> collectedAnswers = {};
//   // static List<String> missingFields = [];
//
//   // Gemini에게 사용자 메시지 전송하고 응답 받기
//   // ✅ 수정: currentJsonContent 인자 추가
//   static Future<ChatCompletionResponse> processUserMessage(
//       String message, Map<String, dynamic> currentJsonContent) async {
//     final url = Uri.parse('${AppConstants.baseApiUrl}/generate_from_gemini');
//
//     // ✅ 수정: current_json 필드를 요청 본문에 포함
//     final response = await http.post(
//       url,
//       headers: {'Content-Type': 'application/json'},
//       body: jsonEncode({
//         "message": message,
//         "lang": "Korean", // 언어 설정
//         "current_json": currentJsonContent, // ✅ 현재까지 누적된 JSON 데이터 전송
//       }),
//     );
//
//     if (response.statusCode == 200) {
//       final Map<String, dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
//       // 여기서 collectedAnswers와 missingFields를 업데이트하는 로직은 UI 레이어 (document_chat_page)로 이동
//       // 대신 파싱된 응답 모델을 반환하여 UI가 상태를 관리하도록 합니다.
//       return ChatCompletionResponse.fromJson(data);
//     } else {
//       throw Exception("Gemini 응답 실패: ${response.statusCode} - ${response.body}");
//     }
//   }
//
// // requestGenerateDocument 함수는 이제 필요 없습니다.
// // processUserMessage 함수가 문서 생성(완료 시)과 질문 요청(미완료 시)을 모두 처리합니다.
// /*
//   static Future<String> requestGenerateDocument() async {
//     final url = Uri.parse('${AppConstants.baseApiUrl}/generate_from_gemini');
//
//     final response = await http.post(
//       url,
//       headers: {'Content-Type': 'application/json'},
//       body: jsonEncode(collectedAnswers),
//     );
//
//     if (response.statusCode == 200) {
//       final result = jsonDecode(response.body);
//       return result["pdf_link"] ?? "링크 없음";
//     } else {
//       throw Exception("문서 생성 실패: ${response.statusCode}");
//     }
//   }
//   */
//
// // isAllRequiredFieldsCollected 함수도 이제 UI 레이어에서 처리
// /*
//   static bool isAllRequiredFieldsCollected() {
//     return missingFields.isEmpty;
//   }
//   */
// }