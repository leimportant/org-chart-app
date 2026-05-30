import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';

class OnboardingPage extends StatefulWidget {
  final VoidCallback onComplete;
  const OnboardingPage({super.key, required this.onComplete});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  final _slides = [
    _SlideData(
      icon: Icons.account_tree_rounded,
      title: 'orgChart',
      gradient: [Color(0xFF667EEA), Color(0xFF764BA2)],
    ),
    _SlideData(
      icon: Icons.touch_app_rounded,
      title: 'dragDrop',
      gradient: [Color(0xFF11998E), Color(0xFF38EF7D)],
    ),
    _SlideData(
      icon: Icons.picture_as_pdf_rounded,
      title: 'export',
      gradient: [Color(0xFFFC5C7D), Color(0xFF6A82FB)],
    ),
    _SlideData(
      icon: Icons.description_rounded,
      title: 'cvAnalyzer',
      gradient: [Color(0xFFF857A6), Color(0xFFFF5858)],
    ),
  ];

  void _next() {
    if (_currentPage < _slides.length - 1) {
      _controller.nextPage(duration: const Duration(milliseconds: 400), curve: Curves.easeOutCubic);
    } else {
      widget.onComplete();
    }
  }

  String _getTitle(String key) {
    final isId = AppStrings.currentLang == 'id';
    switch (key) {
      case 'orgChart': return isId ? 'Buat Struktur\nOrganisasi' : 'Build Your\nOrg Chart';
      case 'dragDrop': return isId ? 'Seret & Lepas' : 'Drag & Drop';
      case 'export': return isId ? 'Ekspor &\nBagikan' : 'Export &\nShare';
      case 'cvAnalyzer': return isId ? 'Analisis CV\nOtomatis' : 'CV Analyzer';
      default: return '';
    }
  }

  String _getSubtitle(String key) {
    final isId = AppStrings.currentLang == 'id';
    switch (key) {
      case 'orgChart': return isId ? 'Buat struktur organisasi yang menarik\ndalam beberapa ketukan' : 'Create beautiful org structures\nin just a few taps';
      case 'dragDrop': return isId ? 'Atur ulang anggota dengan mudah\ncukup seret ke posisi baru' : 'Rearrange members easily\nby dragging to new positions';
      case 'export': return isId ? 'Unduh sebagai gambar atau PDF\nsiap dibagikan' : 'Download as image or PDF\nready to share';
      case 'cvAnalyzer': return isId ? 'Upload PDF atau paste teks CV\ndapatkan skor dan saran perbaikan' : 'Upload PDF or paste CV text\nget score and improvement tips';
      default: return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Animated gradient background
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: _slides[_currentPage].gradient,
              ),
            ),
          ),
          // Subtle pattern overlay
          Positioned.fill(
            child: CustomPaint(painter: _OrgPatternPainter()),
          ),
          SafeArea(
            child: Column(
              children: [
                // Skip
                Align(
                  alignment: Alignment.topRight,
                  child: TextButton(
                    onPressed: widget.onComplete,
                    child: Text(AppStrings.skip, style: const TextStyle(color: Colors.white70, fontSize: 15)),
                  ),
                ),
                // Content
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: _slides.length,
                    onPageChanged: (i) => setState(() => _currentPage = i),
                    itemBuilder: (_, i) {
                      final slide = _slides[i];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 36),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Icon with glass effect
                            Container(
                              width: 140,
                              height: 140,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.15),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 2),
                              ),
                              child: Icon(slide.icon, size: 64, color: Colors.white),
                            ),
                            const SizedBox(height: 48),
                            Text(
                              _getTitle(slide.title),
                              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white, height: 1.2),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _getSubtitle(slide.title),
                              style: TextStyle(fontSize: 15, color: Colors.white.withValues(alpha: 0.85), height: 1.5),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                // Dots
                Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_slides.length, (i) {
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _currentPage == i ? 28 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _currentPage == i ? Colors.white : Colors.white38,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                ),
                // Button
                Padding(
                  padding: const EdgeInsets.fromLTRB(32, 0, 32, 40),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: FilledButton(
                      onPressed: _next,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: _slides[_currentPage].gradient[0],
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                      child: Text(
                        _currentPage == _slides.length - 1 ? AppStrings.getStarted : AppStrings.next,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SlideData {
  final IconData icon;
  final String title;
  final List<Color> gradient;
  const _SlideData({required this.icon, required this.title, required this.gradient});
}

/// Subtle org tree pattern overlay (white, very low opacity)
class _OrgPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final fill = Paint()
      ..color = Colors.white.withValues(alpha: 0.04)
      ..style = PaintingStyle.fill;

    // Draw scattered org tree shapes
    _drawMiniTree(canvas, size.width * 0.1, size.height * 0.1, 0.6, paint, fill);
    _drawMiniTree(canvas, size.width * 0.75, size.height * 0.05, 0.5, paint, fill);
    _drawMiniTree(canvas, size.width * 0.85, size.height * 0.6, 0.4, paint, fill);
    _drawMiniTree(canvas, size.width * 0.05, size.height * 0.7, 0.5, paint, fill);
    _drawMiniTree(canvas, size.width * 0.5, size.height * 0.85, 0.35, paint, fill);
  }

  void _drawMiniTree(Canvas canvas, double x, double y, double s, Paint line, Paint fill) {
    final r = 10.0 * s;
    final gap = 35.0 * s;
    final hGap = 25.0 * s;

    canvas.drawCircle(Offset(x, y), r, fill);
    canvas.drawCircle(Offset(x, y), r, line);
    canvas.drawLine(Offset(x, y + r), Offset(x, y + gap * 0.6), line);
    canvas.drawLine(Offset(x - hGap, y + gap * 0.6), Offset(x + hGap, y + gap * 0.6), line);
    canvas.drawLine(Offset(x - hGap, y + gap * 0.6), Offset(x - hGap, y + gap), line);
    canvas.drawLine(Offset(x + hGap, y + gap * 0.6), Offset(x + hGap, y + gap), line);
    canvas.drawCircle(Offset(x - hGap, y + gap + r * 0.8), r * 0.8, fill);
    canvas.drawCircle(Offset(x - hGap, y + gap + r * 0.8), r * 0.8, line);
    canvas.drawCircle(Offset(x + hGap, y + gap + r * 0.8), r * 0.8, fill);
    canvas.drawCircle(Offset(x + hGap, y + gap + r * 0.8), r * 0.8, line);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
