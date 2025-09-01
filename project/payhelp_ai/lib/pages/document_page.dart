import 'package:flutter/material.dart';
import 'package:collection/collection.dart';
import 'package:payhelp_ai/features/document/document_service.dart';
import 'package:payhelp_ai/pages/pdf_viewer_page.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:payhelp_ai/utils/custom_colors.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:payhelp_ai/features/chat/lang_service.dart';

class DocumentPage extends StatefulWidget {
  DocumentPage({Key? key}) : super(key: key);

  @override
  DocumentPageState createState() => DocumentPageState();
}

class DocumentPageState extends State<DocumentPage> with TickerProviderStateMixin {
  List<DocumentInfo> _documents = [];
  Map<String, List<DocumentInfo>> _groupedDocs = {};
  int _expandedIndex = -1;
  bool _loading = true;
  String? _error;

  Map<String, List<DocumentInfo>> _groupDocuments(List<DocumentInfo> docs) {
    Map<String, List<DocumentInfo>> grouped = {};
    for (var doc in docs) {
      final baseName = doc.name.split('.').first;
      grouped.putIfAbsent(baseName, () => []).add(doc);
    }
    return grouped;
  }

  Future<void> refreshDocuments() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final docs = await DocumentService.fetchDocuments();
      final pdfDocs = docs.where((doc) => doc.type.toLowerCase() == 'pdf').toList();
      final grouped = _groupDocuments(docs);
      setState(() {
        _documents = pdfDocs;
        _groupedDocs = grouped;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    refreshDocuments();
  }

  void _showFormatDialog(String baseName, DocumentInfo pdfDoc, DocumentInfo? hwpDoc) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: payhelpSkyBlue[100],
        title: Text(LangService.t('document_page.document_format_dialog_title')),
        content: Text(LangService.t('document_page.document_format_dialog_content')),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              launchUrl(Uri.parse(pdfDoc.url), mode: LaunchMode.externalApplication);
            },
            child: Text(LangService.t('document_page.download_pdf_button'), style: TextStyle(color: Colors.black, decoration: TextDecoration.underline)),
          ),
          if (hwpDoc != null)
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                launchUrl(Uri.parse(hwpDoc.url), mode: LaunchMode.externalApplication);
              },
              child: Text(LangService.t('document_page.download_hwp_button'), style: TextStyle(color: Colors.black, decoration: TextDecoration.underline)),
            ),
        ],
      ),
    );
  }

  void _openPdfViewer(String url) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PDFViewerPage(url: url),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        backgroundColor: Color(0xFFFEF7FF),
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return Scaffold(
        backgroundColor: Color(0xFFFEF7FF),
        body: Center(child: Text(LangService.t('document_page.error_message_prefix') + _error!)),
      );
    }
    if (_documents.isEmpty) {
      return Scaffold(
        backgroundColor: Color(0xFFFEF7FF),
        body: Center(child: Text(LangService.t('document_page.empty_message'))),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(LangService.t('document_page.page_title')),
        backgroundColor: Color(0xFFFEF7FF),
        foregroundColor: Colors.black,
      ),
      body: ListView.builder(
        key: ValueKey(_expandedIndex),
        itemCount: _documents.length,
        itemBuilder: (context, index) {
          final pdfDoc = _documents[index];
          final baseName = pdfDoc.name.split('.').first;
          final docGroup = _groupedDocs[baseName] ?? [];
          final hwpDoc = docGroup.firstWhereOrNull((doc) => doc.type.toLowerCase() == 'hwp');
          final isExpanded = _expandedIndex == index;

          final parts = pdfDoc.name.split('_');
          final date = parts.length > 2 ? parts[2] : '00000000';
          final time = parts.length > 3 ? parts[3].split('.').first : '000000';
          final dateFormatted = date;
          final timeFormatted = time.substring(0, 4);
          final customIndex = _documents.length - index;
          final customName = LangService.t('document_page.document_name_prefix') + '$customIndex\_${dateFormatted}${timeFormatted}';

          return TweenAnimationBuilder<double>(
            duration: Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            tween: Tween<double>(begin: 0, end: isExpanded ? 1 : 0),
            builder: (context, value, child) {
              return Container(
                margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Color(0xFFFEF7FF),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.2),
                      blurRadius: 6,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    ListTile(
                      key: ValueKey(index),
                      title: Text('📄 $customName'),
                      onTap: () {
                        setState(() {
                          _expandedIndex = isExpanded ? -1 : index;
                        });
                      },
                    ),
                    ClipRect(
                      child: Align(
                        heightFactor: value,
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(LangService.t('document_page.created_date_prefix') + pdfDoc.createdAt),
                              SizedBox(height: 12),
                              Container(
                                width: double.infinity,
                                height: 140,
                                color: Colors.grey[300],
                                child: SfPdfViewer.network(
                                  pdfDoc.url,
                                  canShowScrollHead: false,
                                  canShowScrollStatus: false,
                                  scrollDirection: PdfScrollDirection.vertical,
                                  pageSpacing: 0,
                                  enableDoubleTapZooming: false,
                                ),
                              ),
                              SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  ElevatedButton.icon(
                                    onPressed: () => _openPdfViewer(pdfDoc.url),
                                    icon: Icon(Icons.open_in_full, size: 14),
                                    label: Text(LangService.t('document_page.view_full_button'), style: TextStyle(fontSize: 14)),
                                    style: ElevatedButton.styleFrom(
                                        foregroundColor: Colors.black,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(120),
                                        ),
                                        padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                                        minimumSize: Size(30, 40)
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  ElevatedButton.icon(
                                    onPressed: () => _showFormatDialog(baseName, pdfDoc, hwpDoc),
                                    icon: Icon(Icons.download, size: 14),
                                    label: Text(LangService.t('document_page.download_button'), style: TextStyle(fontSize: 14)),
                                    style: ElevatedButton.styleFrom(
                                        foregroundColor: Colors.black,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                                        minimumSize: Size(30, 40)
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
