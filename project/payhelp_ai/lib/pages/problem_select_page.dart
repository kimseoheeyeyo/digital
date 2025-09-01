import 'package:flutter/material.dart';
import '../features/chat/lang_service.dart'; // 다국어 처리
import 'document_guide_page.dart';
import '../utils/gpt_chat_button.dart';

class ProblemSelectPage extends StatelessWidget {
  const ProblemSelectPage({super.key});

  // ✅ 문제 타입 인덱스 enum-like 상수
  static const int wageCounseling = 0;

  @override
  Widget build(BuildContext context) {
    // ✅ 다국어 문제 리스트 (UI 출력용)
    final problems = [
      LangService.t('problem_select_page.problem_list0'),
      LangService.t('problem_select_page.problem_list1'),
      LangService.t('problem_select_page.problem_list2'),
      LangService.t('problem_select_page.problem_list3'),
      LangService.t('problem_select_page.problem_list4'),
      LangService.t('problem_select_page.problem_list5'),
    ];

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 60, 16, 16),
        child: Column(
          children: [
            Text(
              LangService.t('problem_select_page.title'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: problems.length,
                itemBuilder: (context, index) {
                  final problem = problems[index];
                  return Card(
                    child: ListTile(
                      title: Text(problem),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () {
                        if (index == wageCounseling) {
                          Navigator.pushNamed(context, '/wage-couns');
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DocumentGuidePage(
                                problemIndex: index,
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            Text(
              LangService.t('problem_select_page.inquiry_prompt'),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              LangService.t('problem_select_page.inquiry_info'),
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            const GPTChatButton(),

            const SizedBox(height: 12), // 버튼 간 간격

            ElevatedButton.icon(
              onPressed: () {
                Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
              },
              icon: const Icon(Icons.language),
              label: Text(LangService.t('common.change_language')),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
