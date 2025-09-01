import 'package:flutter/material.dart';
import 'package:payhelp_ai/features/chat/lang_service.dart';

class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(LangService.t('support_page.title'))),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Text(
              LangService.t('support_page.headline'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text(
              LangService.t('support_page.description_main'),
              style: const TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 20),
            Text(
              LangService.t('support_page.subsection_title'),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              LangService.t('support_page.institution_info'),
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 24),
            Text(
              LangService.t('support_page.anonymous_info'),
              style: const TextStyle(fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}

