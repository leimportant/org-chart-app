import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ExportService {
  static Future<Uint8List?> captureToImage(GlobalKey key) async {
    final boundary =
        key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return null;

    final image = await boundary.toImage(pixelRatio: 3.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData?.buffer.asUint8List();
  }

  static Future<void> exportAsImage(GlobalKey key) async {
    final bytes = await captureToImage(key);
    if (bytes == null) return;

    await Printing.sharePdf(
      bytes: bytes,
      filename: 'org_chart.png',
    );
  }

  static Future<void> exportAsPdf(GlobalKey key) async {
    final bytes = await captureToImage(key);
    if (bytes == null) return;

    final pdf = pw.Document();
    final image = pw.MemoryImage(bytes);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.landscape,
        build: (context) => pw.Center(
          child: pw.Image(image, fit: pw.BoxFit.contain),
        ),
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) => pdf.save(),
      name: 'org_chart.pdf',
    );
  }

  static Future<void> shareImage(GlobalKey key) async {
    final bytes = await captureToImage(key);
    if (bytes == null) return;

    await Printing.sharePdf(bytes: bytes, filename: 'org_chart.png');
  }
}
