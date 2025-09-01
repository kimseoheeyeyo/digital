import 'package:flutter/material.dart';
import 'package:payhelp_ai/utils/custom_colors.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:syncfusion_flutter_core/theme.dart';
import 'package:payhelp_ai/features/chat/lang_service.dart'; // ✅ LangService 추가

class PDFViewerPage extends StatelessWidget {
  final String url;

  const PDFViewerPage({Key? key, required this.url}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(LangService.t('pdf_viewer_page.title')), // ✅ 다국어 적용
        backgroundColor: const Color(0xFFFEF7FF),
      ),
      body: SfPdfViewerTheme(
        data: SfPdfViewerThemeData(
          backgroundColor: const Color(0xFFFEF7FF),
        ),
        child: SfPdfViewer.network(
          url,
          canShowScrollHead: true,
          canShowScrollStatus: true,
          enableDoubleTapZooming: true,
        ),
      ),
    );
  }
}
