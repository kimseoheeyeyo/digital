import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:payhelp_ai/core/constants.dart';
import 'package:payhelp_ai/utils/custom_colors.dart';
import 'package:payhelp_ai/features/chat/lang_service.dart'; // ✅ LangService 추가

class WageCounselingPage extends StatefulWidget {
  const WageCounselingPage({Key? key}) : super(key: key);

  @override
  State<WageCounselingPage> createState() => _WageCounselingPageState();
}

class _WageCounselingPageState extends State<WageCounselingPage> with AutomaticKeepAliveClientMixin {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<Map<String, String>> messages = [];
  bool _loading = false;

  Future<void> _sendMessage(String input) async {
    if (input.trim().isEmpty) return;

    setState(() {
      messages.add({'role': 'user', 'content': input});
      _controller.clear();
      messages.add({'role': 'loading', 'content': ''});
      _loading = true;
    });
    _scrollToBottom();

    try {
      final response = await http.post(
        Uri.parse('${AppConstants.baseApiUrl}/gpt_wage'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "message": input,
          "lang": LangService.lang, // ✅ 여기가 중요!
        }),
      );

      setState(() {
        messages.removeWhere((msg) => msg["role"] == "loading");
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          messages.add({'role': 'assistant', 'content': data['reply']});
        } else {
          messages.add({'role': 'assistant', 'content': '⚠️ 서버 오류: ${response.statusCode}'});
        }
      });
    } catch (e) {
      setState(() {
        messages.removeWhere((msg) => msg["role"] == "loading");
        messages.add({'role': 'assistant', 'content': '⚠️ 네트워크 오류: $e'});
      });
    }

    _loading = false;
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(LangService.t("wage_counseling_page.title")), // ✅ 타이틀 번역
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
                  final role = messages[index]["role"];
                  final content = messages[index]["content"];

                  if (role == "loading") {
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

                  return Container(
                    alignment: role == "user" ? Alignment.centerRight : Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
                      decoration: BoxDecoration(
                        color: role == "user"
                            ? CustomColors.userMessageColor
                            : CustomColors.botMessageColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(content ?? "", style: const TextStyle(fontSize: 16)),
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
                    onSubmitted: _sendMessage,
                    decoration: InputDecoration.collapsed(
                      hintText: LangService.t("wage_counseling_page.input_hint"), // ✅ 입력창 번역
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: () => _sendMessage(_controller.text),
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
