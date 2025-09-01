import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart'; // .env 로드용 패키지 추가
import 'package:payhelp_ai/pages/language_select_page.dart';
import 'package:payhelp_ai/services/api_service.dart';

import 'pages/document_chat_page.dart'; // 최승희_진정서 생성 import
import 'pages/problem_select_page.dart';
import 'pages/how_to_report_page.dart';
import 'pages/chat_page.dart';
import 'pages/support_page.dart';
import 'pages/wage_calc_page.dart'; // 서희_임금 체불 계산기 import
import 'pages/wage_counseling_page.dart'; // 해찬_임금 상담 import
import 'package:payhelp_ai/features/chat/lang_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(); // .env 파일 로드

  runApp(const MyApp()); // ✅ 앱 먼저 실행

}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '노동자 권리 도우미',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.teal,
        useMaterial3: true,
      ),
      home: LanguageSelectPage(),
      routes: {
        '/how-to-report': (context) => const HowToReportPage(),
        '/chat': (context) => ChatPage(),
        '/support': (context) => const SupportPage(),
        '/wage-calc': (context) => const WageCalcPage(),
        '/petition': (context) => const DocumentChatPage(),
        '/wage-couns': (context) => const WageCounselingPage(),
      },
    );
  }
}
