import 'package:flutter/material.dart';
import '../utils/gpt_chat_button.dart';
import '../features/chat/lang_service.dart';

class ReportStepsPage extends StatelessWidget {
  final String problemType;

  const ReportStepsPage({super.key, required this.problemType});

  List<Map<String, String>> getStepsByProblemType(String type) {
    String firstTitleKey = '';
    String firstDescKey = '';

    switch (type) {
      case '임금 체불':
        firstTitleKey = 'step1_wage';
        firstDescKey = 'desc1_wage';
        break;
      case '폭언·폭행':
        firstTitleKey = 'step1_abuse';
        firstDescKey = 'desc1_abuse';
        break;
      case '부당 해고':
        firstTitleKey = 'step1_dismiss';
        firstDescKey = 'desc1_dismiss';
        break;
      case '장시간 근무':
        firstTitleKey = 'step1_overtime';
        firstDescKey = 'desc1_overtime';
        break;
      case '기타':
      default:
        firstTitleKey = 'step1_other';
        firstDescKey = 'desc1_other';
    }

    return [
      {
        'title': LangService.t('report_steps_page.$firstTitleKey'),
        'description': LangService.t('report_steps_page.$firstDescKey')
      },
      {
        'title': LangService.t('report_steps_page.step2'),
        'description': LangService.t('report_steps_page.desc2')
      },
      {
        'title': LangService.t('report_steps_page.step3'),
        'description': LangService.t('report_steps_page.desc3')
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    final steps = getStepsByProblemType(problemType);
    final descriptionKey = () {
      switch (problemType) {
        case '임금 체불':
          return 'description_wage';
        case '폭언·폭행':
          return 'description_abuse';
        case '부당 해고':
          return 'description_dismiss';
        case '장시간 근무':
          return 'description_overtime';
        case '기타':
        default:
          return 'description_other';
      }
    }();

    return Scaffold(
      appBar: AppBar(title: Text(LangService.t('report_steps_page.title'))),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              LangService.t('report_steps_page.$descriptionKey'),
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: steps.length,
                itemBuilder: (context, index) {
                  final step = steps[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      title: Text(
                        step['title']!,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(step['description']!),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/how-to-report');
                  },
                  child: Text(LangService.t('report_steps_page.button_how_to_report')),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/petition');
                  },
                  child: Text(LangService.t('report_steps_page.button_create_petition')),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              LangService.t('report_steps_page.illegal_notice_title'),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              LangService.t('report_steps_page.illegal_notice_description'),
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pushNamed(context, '/support');
              },
              icon: const Icon(Icons.volunteer_activism),
              label: Text(LangService.t('report_steps_page.button_see_protection')),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
            ),
            const SizedBox(height: 24),
            const GPTChatButton(),
          ],
        ),
      ),
    );
  }
}
