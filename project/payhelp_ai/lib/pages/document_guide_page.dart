import 'package:flutter/material.dart';
import 'report_steps_page.dart';
import '../utils/gpt_chat_button.dart';
import '../features/chat/lang_service.dart';

class DocumentGuidePage extends StatelessWidget {
  final int problemIndex;

  const DocumentGuidePage({super.key, required this.problemIndex});

  static const problemTypesKo = [
    '임금 상담',
    '임금 체불',
    '부당 해고',
    '폭언·폭행',
    '장시간 근무',
    '기타'
  ];

  Map<String, Map<String, List<String>>> getDocumentsByType() {
    return {
      '임금 체불': {
        '필수': [
          LangService.t('document_names.employment_contract'),
          LangService.t('document_names.pay_statement'),
          LangService.t('document_names.bank_record')
        ],
        '권장': [
          LangService.t('document_names.time_record'),
          LangService.t('document_names.recorded_audio')
        ],
      },
      '부당 해고': {
        '필수': [
          LangService.t('document_names.dismissal_notice'),
          LangService.t('document_names.employment_contract')
        ],
        '권장': [
          LangService.t('document_names.resignation_proof'),
          LangService.t('document_names.dismissal_recording')
        ],
      },
      '폭언·폭행': {
        '필수': [
          LangService.t('document_names.recorded_audio'),
          LangService.t('document_names.witness_statement')
        ],
        '권장': [
          LangService.t('document_names.medical_report'),
          LangService.t('document_names.cctv_video')
        ],
      },
      '장시간 근무': {
        '필수': [
          LangService.t('document_names.time_record'),
          LangService.t('document_names.employment_contract')
        ],
        '권장': [
         LangService.t('document_names.pay_statement')
        ],
      },
      '기타': {
        '필수': [
         LangService.t('document_names.incident_summary')
        ],
        '권장': [
         LangService.t('document_names.supporting_material')
        ],
      },
    };
  }

  @override
  Widget build(BuildContext context) {
    final koType = problemTypesKo[problemIndex];
    final localizedType = LangService.t('problem_select_page.problem_list$problemIndex');
    final documents = getDocumentsByType()[koType];

    return Scaffold(
      appBar: AppBar(title: Text(LangService.t('document_guide_page.page_title_prefix') + localizedType)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              LangService.t('document_guide_page.instruction_message')
                  .replaceAll('{{problem_type}}', localizedType),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            if (documents != null) ...[
              Text(LangService.t('document_guide_page.required_documents_title'), style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ...documents['필수']!.map((doc) => ListTile(
                leading: const Icon(Icons.check_circle, color: Colors.teal),
                title: Text(doc),
              )),
              const SizedBox(height: 16),
              Text(LangService.t('document_guide_page.recommended_documents_title'), style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ...documents['권장']!.map((doc) => ListTile(
                leading: const Icon(Icons.info_outline, color: Colors.grey),
                title: Text(doc),
              )),
            ] else
              Text(LangService.t('document_guide_page.no_document_info')),

            const SizedBox(height: 16),

            if (koType == '임금 체불') ...[
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, '/wage-calc');
                },
                icon: const Icon(Icons.calculate, color: Colors.white),
                label: Text(LangService.t('document_guide_page.wage_calc_button'), style: const TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  backgroundColor: Colors.teal,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 16),
            ],

            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ReportStepsPage(problemType: localizedType),
                  ),
                );
              },
              icon: const Icon(Icons.arrow_forward),
              label: Text(LangService.t('document_guide_page.report_step_button')),
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
            ),
            const SizedBox(height: 16),
            const GPTChatButton(),
          ],
        ),
      ),
    );
  }
}
