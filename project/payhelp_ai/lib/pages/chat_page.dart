import 'package:flutter/material.dart';
import 'package:payhelp_ai/utils/custom_colors.dart';
import 'package:payhelp_ai/services/api_service.dart';
import 'package:payhelp_ai/features/chat/lang_service.dart'; // ✅ 다국어 처리 추가

class ChatPage extends StatefulWidget {
  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> with AutomaticKeepAliveClientMixin {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<Map<String, String>> messages = [];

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

  void _handleSubmitted(String text) async {
    if (text.trim().isEmpty) return;

    setState(() {
      messages.add({"role": "user", "content": text});
      _controller.clear();
      messages.add({"role": "loading", "content": ""});
    });
    _scrollToBottom();

    await Future.delayed(Duration(milliseconds: 100));

    try {
      final gptResponse = await ApiService.askGpt(text);

      setState(() {
        messages.removeWhere((msg) => msg["role"] == "loading");
        messages.add({"role": "assistant", "content": gptResponse});
      });
      _scrollToBottom();
    } catch (e) {
      setState(() {
        messages.removeWhere((msg) => msg["role"] == "loading");
        messages.add({
          "role": "assistant",
          "content": "${LangService.t('chat_page.error_message')} $e"
        });
      });
      _scrollToBottom();
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(LangService.t("chat_page.page_title")), // ✅ 번역된 타이틀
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
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.7,
                      ),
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
                    onSubmitted: _handleSubmitted,
                    decoration: InputDecoration.collapsed(
                      hintText: LangService.t("chat_page.hint_input_message"), // ✅ 입력 힌트 번역
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: () => _handleSubmitted(_controller.text),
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
