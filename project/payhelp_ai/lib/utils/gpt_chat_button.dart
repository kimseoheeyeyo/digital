import 'package:flutter/material.dart';
import 'package:payhelp_ai/features/chat/lang_service.dart'; // ✅ 올바른 절대 경로

class GPTChatButton extends StatelessWidget {
  const GPTChatButton({super.key});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () {
        Navigator.pushNamed(context, '/chat');
      },
      icon: const Icon(Icons.chat),
      label: Text(LangService.t('gpt_button.gpt_button')),
      style: ElevatedButton.styleFrom(
        minimumSize: const Size.fromHeight(50),
      ),
    );
  }
}
