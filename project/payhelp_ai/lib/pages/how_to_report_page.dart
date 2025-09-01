import 'package:flutter/material.dart';
import 'package:payhelp_ai/features/chat/lang_service.dart';

class HowToReportPage extends StatelessWidget {
  const HowToReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(LangService.t('how_to_report_page.page_title'))),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Text(
              LangService.t('how_to_report_page.section_check_before'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              '- ${LangService.t('how_to_report_page.check_before_1')}\n'
                  '- ${LangService.t('how_to_report_page.check_before_2')}\n'
                  '- ${LangService.t('how_to_report_page.check_before_3')}\n',
            ),
            const SizedBox(height: 24),
            Text(
              LangService.t('how_to_report_page.section_how_to_write'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              '- ${LangService.t('how_to_report_page.how_to_write_1')}\n'
                  '- ${LangService.t('how_to_report_page.how_to_write_2')}\n'
                  '  • ${LangService.t('how_to_report_page.how_to_write_2_1')}\n'
                  '  • ${LangService.t('how_to_report_page.how_to_write_2_2')}\n'
                  '  • ${LangService.t('how_to_report_page.how_to_write_2_3')}\n',
            ),
            const SizedBox(height: 24),
            Text(
              LangService.t('how_to_report_page.section_how_to_submit'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              '- ${LangService.t('how_to_report_page.submit_1')}\n'
                  '- ${LangService.t('how_to_report_page.submit_2')}\n',
            ),
            const SizedBox(height: 24),
            Text(
              LangService.t('how_to_report_page.section_notice'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              '- ${LangService.t('how_to_report_page.notice_1')}\n'
              '- ${LangService.t('how_to_report_page.notice_2')}\n'
              '- ${LangService.t('how_to_report_page.notice_3')}\n',
            ),
          ],
        ),
      ),
    );
  }
}
