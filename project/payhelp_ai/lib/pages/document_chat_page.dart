import 'package:flutter/material.dart';
import 'package:payhelp_ai/utils/custom_colors.dart';
import 'package:payhelp_ai/features/document/document_service.dart';
import 'package:payhelp_ai/pages/document_page.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:payhelp_ai/features/chat/lang_service.dart'; // ✅ 다국어 처리 추가

class DocumentChatPage extends StatefulWidget {
  const DocumentChatPage({Key? key}) : super(key: key);

  @override
  State<DocumentChatPage> createState() => _DocumentChatPageState();
}

class _DocumentChatPageState extends State<DocumentChatPage> with AutomaticKeepAliveClientMixin {
  final List<Map<String, dynamic>> messages = [];
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Map<String, dynamic> _currentPetitionData = {};

  @override
  void initState() {
    super.initState();
    _showInitialGreeting();
  }

  void _showInitialGreeting() {
    final userLanguage = 'ko';
    String greetingMessage = userLanguage == 'ko'
        ? '''안녕하세요! 진정서 작성을 도와드릴게요. 진정을 위해 아래 정보가 필요합니다. 한 번에 알려주셔도 되고, 하나씩 답하셔도 됩니다.

1단계: 진정인 정보
- 이름, 주민등록번호, 주소, 전화번호, 이메일
- 문자 수신 여부 (예/아니오)
- 노동포털 통지 여부 (예/아니오)

2단계: 피진정인 및 사업장 정보
- 이름, 회사명, 주소, 전화번호, 근로자 수, 사업장 형태

3단계: 근무 정보 및 체불 금액
- 입사일/퇴사일, 퇴직 여부, 업무 내용, 계약서 유무, 임금 지급일
- 체불 임금/퇴직금/기타 금액

4단계: 기타 정보
- 진정 내용 요약, 제출일, 관할 고용노동청, 첨부파일 유무

예시)
저는 김진수이고 주민등록번호는 900101-1234567입니다.
주소는 서울 강동구이고 전화번호는 010-1111-2222, 이메일은 jinsoo@gmail.com입니다.
회사명은 한국소프트웨어시스템이고 서울시 금천구에서 일했으며, 입사일은 2023년 3월 1일, 퇴사일은 2024년 5월 30일입니다. 체불 임금은 약 300만 원입니다.'''
        : "Hello! Please tell me about your petition.";

    setState(() {
      messages.add({"role": "assistant", "content": greetingMessage});
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _launchUrl(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('링크를 열 수 없습니다: $urlString')),
        );
      }
    }
  }

  void _handleSubmitted(String text) async {
    if (text.trim().isEmpty) return;

    setState(() {
      messages.add({"role": "user", "content": text});
      _controller.clear();
      messages.add({"role": "assistant", "content": "__loading_document__"});
    });
    _scrollToBottom();

    try {
      final userLang = 'ko';
      final response = await DocumentService.generatePetitionDocument(
          text, userLang, _currentPetitionData);

      setState(() {
        messages.removeWhere((m) => m["content"] == "__loading_document__");

        if (response.jsonContent != null) {
          _currentPetitionData = response.jsonContent!;
        }

        final status = response.status;
        if (status == "complete") {
          messages.add({
            "role": "assistant",
            "content": LangService.t("document_chat_page.document_complete"),
          });
          _currentPetitionData = {};
        } else if (status == "incomplete") {
          final questions = response.questions;
          if (questions != null && questions.isNotEmpty) {
            final questionText = questions.values.join('\n');
            messages.add({
              "role": "assistant",
              "content": LangService.t("document_chat_page.document_incomplete")
                  .replaceAll("{{questions}}", questionText),
            });
          } else {
            messages.add({
              "role": "assistant",
              "content": LangService.t("document_chat_page.document_retry_message"),
            });
          }
        } else {
          messages.add({
            "role": "assistant",
            "content": LangService.t("document_chat_page.document_unknown_error"),
          });
        }
      });
    } catch (e) {
      setState(() {
        messages.removeWhere((m) => m["content"] == "__loading_document__");
        messages.add({
          "role": "assistant",
          "content": "⚠️ 오류가 발생했습니다: $e\n서버 응답을 확인해주세요."
        });
      });
      print("Error during document generation: $e");
    }

    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(LangService.t("document_chat_page.page_title")),
        backgroundColor: const Color(0xFFFEF7FF),
        foregroundColor: Colors.black,
      ),
      body: Column(
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => FocusScope.of(context).unfocus(),
              child: ListView.builder(
                controller: _scrollController,
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final message = messages[index];
                  final role = message["role"];
                  final content = message["content"];
                  final pdfLink = message["pdf_link"];
                  final hwpLink = message["hwp_link"];

                  if (content == "__loading_document__") {
                    return Container(
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
                          ),
                        ),
                      ),
                    );
                  }

                  Alignment alignment = Alignment.centerLeft;
                  Color backgroundColor = CustomColors.botMessageColor;

                  if (role == "user") {
                    alignment = Alignment.centerRight;
                    backgroundColor = CustomColors.userMessageColor;
                  }

                  return Container(
                    alignment: alignment,
                    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
                      decoration: BoxDecoration(
                        color: backgroundColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(content ?? "", style: const TextStyle(fontSize: 16)),
                          if (pdfLink != null && pdfLink.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: GestureDetector(
                                onTap: () => _launchUrl(pdfLink),
                                child: Text(
                                  LangService.t("document_chat_page.button_open_pdf"),
                                  style: const TextStyle(
                                    color: Colors.blue,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ),
                          if (hwpLink != null && hwpLink.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 4.0),
                              child: GestureDetector(
                                onTap: () => _launchUrl(hwpLink),
                                child: Text(
                                  LangService.t("document_chat_page.button_open_hwp"),
                                  style: const TextStyle(
                                    color: Colors.blue,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    onSubmitted: _handleSubmitted,
                    decoration: InputDecoration.collapsed(
                      hintText: LangService.t("document_chat_page.hint_input_message"),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: () => _handleSubmitted(_controller.text),
                ),
                IconButton(
                  icon: const Icon(Icons.description_outlined),
                  tooltip: LangService.t("document_chat_page.tooltip_document_list"),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => DocumentPage()),
                    );
                  },
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}
