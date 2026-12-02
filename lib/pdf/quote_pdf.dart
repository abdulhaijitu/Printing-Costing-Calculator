import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../core/company.dart';
import '../core/models.dart';
import 'quote_html.dart';

String? _fontRegular;
String? _fontBold;

Future<void> _loadFonts() async {
  if (_fontRegular != null) return;
  try {
    final r = await rootBundle.load('assets/fonts/NotoSansBengali-Regular.ttf');
    final b = await rootBundle.load('assets/fonts/NotoSansBengali-Bold.ttf');
    _fontRegular = base64Encode(r.buffer.asUint8List());
    _fontBold = base64Encode(b.buffer.asUint8List());
  } catch (_) {
    // The WebView falls back to the system Bangla font.
  }
}

/// Builds the customer quote PDF from HTML via the platform renderer, which
/// shapes Bangla correctly (the pure-Dart pdf package cannot). The second
/// value is kept for the caller's "font missing" notice; always true here.
Future<(Uint8List, bool)> buildQuotePdf(Estimate e,
    {required bool isPro, CompanyProfile? company}) async {
  await _loadFonts();
  final html = quoteHtml(e,
      isPro: isPro,
      company: company,
      fontRegularB64: _fontRegular,
      fontBoldB64: _fontBold);
  final bytes = await Printing.convertHtml(html: html, format: PdfPageFormat.a4);
  return (bytes, true);
}

Future<bool> shareQuotePdf(Estimate e,
    {required bool isPro, CompanyProfile? company}) async {
  final (bytes, fontOk) =
      await buildQuotePdf(e, isPro: isPro, company: company);
  final name = 'quote_${e.customer.replaceAll(RegExp(r'[^\w]+'), '_')}.pdf';
  await Printing.sharePdf(bytes: bytes, filename: name);
  return fontOk;
}
