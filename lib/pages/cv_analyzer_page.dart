import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import '../l10n/app_strings.dart';
import '../services/cv_analyzer_service.dart';
import '../services/gemini_service.dart';

class CvAnalyzerPage extends StatefulWidget {
  final bool embedded;
  const CvAnalyzerPage({super.key, this.embedded = false});

  @override
  State<CvAnalyzerPage> createState() => _CvAnalyzerPageState();
}

class _CvAnalyzerPageState extends State<CvAnalyzerPage> {
  final _textCtrl = TextEditingController();
  CvAnalysisResult? _result;
  Map<String, dynamic>? _aiResult;
  bool _loading = false;
  String? _fileName;

  @override
  void initState() {
    super.initState();
    _textCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPdf() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result == null || result.files.isEmpty) return;

    setState(() => _loading = true);
    try {
      Uint8List bytes;
      if (kIsWeb) {
        bytes = result.files.first.bytes!;
      } else {
        bytes = await File(result.files.first.path!).readAsBytes();
      }
      final doc = PdfDocument(inputBytes: bytes);
      final text = PdfTextExtractor(doc).extractText();
      doc.dispose();

      setState(() {
        _textCtrl.text = text;
        _fileName = result.files.first.name;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to read PDF: $e')),
      );
    }
  }

  void _analyze() async {
    if (_textCtrl.text.trim().isEmpty) return;
    setState(() { _loading = true; _result = null; _aiResult = null; });

    // Always run rule-based
    final ruleResult = CvAnalyzerService.analyze(_textCtrl.text);

    // Try Gemini AI if available
    Map<String, dynamic>? aiData;
    if (GeminiService.isAvailable) {
      final json = await GeminiService.analyzeCv(_textCtrl.text);
      if (json != null) {
        try { aiData = jsonDecode(json); } catch (_) {}
      }
    }

    setState(() { _result = ruleResult; _aiResult = aiData; _loading = false; });
  }

  void _reset() {
    setState(() {
      _result = null;
      _aiResult = null;
      _textCtrl.clear();
      _fileName = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.embedded) {
      return _result != null ? _buildResult() : _buildInput();
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('CV Analyzer'),
        actions: [
          if (_result != null)
            IconButton(icon: const Icon(Icons.refresh), onPressed: _reset, tooltip: 'Reset'),
        ],
      ),
      body: _result != null ? _buildResult() : _buildInput(),
    );
  }

  Widget _buildInput() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header gradient card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFF857A6), Color(0xFFFF5858)]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                const Icon(Icons.description_rounded, size: 40, color: Colors.white),
                const SizedBox(height: 10),
                Text(
                  AppStrings.currentLang == 'id' ? 'Analisis CV Anda' : 'Analyze Your CV',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  AppStrings.currentLang == 'id'
                      ? 'Paste teks CV atau upload file PDF'
                      : 'Paste CV text or upload a PDF file',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Upload button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _loading ? null : _pickPdf,
              icon: _loading
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.upload_file),
              label: Text(_fileName ?? (AppStrings.currentLang == 'id' ? 'Upload PDF' : 'Upload PDF')),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.all(16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Or divider
          Row(
            children: [
              Expanded(child: Divider(color: Colors.grey.shade300)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(AppStrings.currentLang == 'id' ? 'atau paste teks' : 'or paste text',
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
              ),
              Expanded(child: Divider(color: Colors.grey.shade300)),
            ],
          ),
          const SizedBox(height: 16),

          // Text input
          TextField(
            controller: _textCtrl,
            maxLines: 12,
            decoration: InputDecoration(
              hintText: AppStrings.currentLang == 'id'
                  ? 'Paste isi CV di sini...'
                  : 'Paste your CV content here...',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
            ),
          ),
          const SizedBox(height: 20),

          // Analyze button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton.icon(
              onPressed: !_loading && _textCtrl.text.trim().isNotEmpty ? _analyze : null,
              icon: _loading ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.analytics),
              label: Text(_loading ? 'Analyzing...' : (AppStrings.currentLang == 'id' ? 'Analisis CV' : 'Analyze CV'),
                  style: const TextStyle(fontSize: 16)),
              style: FilledButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            ),
          ),
          if (GeminiService.isAvailable) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.auto_awesome, size: 14, color: Colors.purple.shade300),
                const SizedBox(width: 4),
                Text('Powered by Gemini AI', style: TextStyle(fontSize: 11, color: Colors.purple.shade300)),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildResult() {
    final r = _result!;
    final scoreColor = r.score >= 80
        ? Colors.green
        : r.score >= 60
            ? Colors.orange
            : Colors.red;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Score card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [scoreColor.shade700, scoreColor.shade400]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Text('${r.score}', style: const TextStyle(fontSize: 56, fontWeight: FontWeight.bold, color: Colors.white)),
                const Text('/100', style: TextStyle(fontSize: 18, color: Colors.white70)),
                const SizedBox(height: 8),
                Text(r.tips.first, style: const TextStyle(color: Colors.white, fontSize: 14)),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Stats row
          Row(
            children: [
              _statCard(Icons.text_fields, '${r.wordCount}', AppStrings.currentLang == 'id' ? 'Kata' : 'Words'),
              const SizedBox(width: 12),
              _statCard(Icons.star, '${r.skillsFound}', 'Skills'),
              const SizedBox(width: 12),
              _statCard(Icons.check_circle, '${r.sections.where((s) => s.found).length}/5', 'Sections'),
            ],
          ),
          const SizedBox(height: 20),

          // Sections check
          Text(AppStrings.currentLang == 'id' ? 'Kelengkapan Section' : 'Section Checklist',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...r.sections.map((s) => ListTile(
            dense: true,
            leading: Icon(
              s.found ? Icons.check_circle : Icons.cancel,
              color: s.found ? Colors.green : Colors.red.shade300,
              size: 22,
            ),
            title: Text(s.name),
            trailing: Text('+${s.points}', style: TextStyle(color: s.found ? Colors.green : Colors.grey, fontWeight: FontWeight.bold)),
          )),
          const SizedBox(height: 20),

          // Tips
          Text(AppStrings.currentLang == 'id' ? 'Saran Perbaikan' : 'Improvement Tips',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...r.tips.skip(1).map((tip) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.lightbulb_outline, size: 18, color: Colors.amber),
                const SizedBox(width: 8),
                Expanded(child: Text(tip, style: const TextStyle(fontSize: 13))),
              ],
            ),
          )),

          // AI Result (if available)
          if (_aiResult != null) ...[
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Colors.purple.shade50, Colors.blue.shade50]),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.purple.shade100),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.auto_awesome, size: 18, color: Colors.purple.shade400),
                      const SizedBox(width: 6),
                      Text('AI Analysis', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.purple.shade700)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_aiResult!['summary'] != null)
                    Text(_aiResult!['summary'], style: const TextStyle(fontSize: 13)),
                  if (_aiResult!['strengths'] != null) ...[
                    const SizedBox(height: 12),
                    Text('Strengths:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: Colors.green.shade700)),
                    ...(_aiResult!['strengths'] as List).map((s) => Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(children: [Icon(Icons.check, size: 14, color: Colors.green.shade400), const SizedBox(width: 6), Expanded(child: Text('$s', style: const TextStyle(fontSize: 12)))]),
                    )),
                  ],
                  if (_aiResult!['improvements'] != null) ...[
                    const SizedBox(height: 12),
                    Text('Improvements:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: Colors.orange.shade700)),
                    ...(_aiResult!['improvements'] as List).map((s) => Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(children: [Icon(Icons.arrow_right, size: 14, color: Colors.orange.shade400), const SizedBox(width: 6), Expanded(child: Text('$s', style: const TextStyle(fontSize: 12)))]),
                    )),
                  ],
                  if (_aiResult!['keyword_suggestions'] != null) ...[
                    const SizedBox(height: 12),
                    Text('Suggested Keywords:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: Colors.blue.shade700)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: (_aiResult!['keyword_suggestions'] as List).map((k) => Chip(
                        label: Text('$k', style: const TextStyle(fontSize: 11)),
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                      )).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _statCard(IconData icon, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(label, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }
}
