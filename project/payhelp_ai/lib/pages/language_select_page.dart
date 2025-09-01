import 'package:flutter/material.dart';
import 'package:payhelp_ai/features/chat/lang_service.dart';
import 'package:payhelp_ai/pages/problem_select_page.dart';
import '../services/api_service.dart';
import '../utils/translated_ko.dart';

class LanguageSelectPage extends StatefulWidget {
  const LanguageSelectPage({super.key});

  @override
  State<LanguageSelectPage> createState() => _LanguageSelectPageState();
}

class _LanguageSelectPageState extends State<LanguageSelectPage> {
  String? selectedLang;

  final Map<String, String> languageOptions = {
    'Korean (한국어)': 'ko',
    'Chinese (中文)': 'zh',
    'English (English)': 'en',
    'Filipino (Filipino)': 'fil',
    'Japanese (日本語)': 'ja',
    'Thai (ภาษาไทย)': 'th',
    'Uzbek (Oʻzbek)': 'uz',
    'Vietnamese (Tiếng Việt)': 'vi',
  };

  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 40),

            // 🤖 GPT 이미지
            Center(
              child: Image.asset(
                'assets/images/gpt_bot.jpg',
                width: 120,
                height: 120,
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              "국가를 선택해주세요",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 30),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: '국가 선택',
                ),
                value: selectedLang,
                isExpanded: true,
                items: languageOptions.keys.map((label) {
                  return DropdownMenuItem<String>(
                    value: languageOptions[label],
                    child: Text(label),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedLang = value;
                  });
                },
              ),
            ),

            const SizedBox(height: 40),

            _loading
                ? const CircularProgressIndicator()
                : ElevatedButton(
              onPressed: selectedLang == null
                  ? null
                  : () async {
                setState(() => _loading = true);

                // ✅ 선택한 언어 저장
                await LangService.setLang(selectedLang!);

                if (selectedLang == 'ko') {
                  // 한국어는 번역 API 호출 없이 직접 세팅
                  LangService.setTranslatedTexts(flattenedKo);
                  print("✅ 한국어 선택: flattenedKo 적용 완료");
                } else {
                  // ✅ Gemini 번역 API 호출 및 결과 저장
                  final translated = await ApiService.translateAllKoTexts();
                  LangService.setTranslatedTexts(translated);
                  print("✅ 번역 완료: ${translated.length}개 항목");
                }

                setState(() => _loading = false);

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ProblemSelectPage(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
              ),
              child: const Text("다음으로", style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}
