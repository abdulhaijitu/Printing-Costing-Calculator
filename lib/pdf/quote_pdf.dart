import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../core/company.dart';
import '../core/models.dart';
import 'quote_raster.dart';

/// Embeds a page rendered by [renderQuotePages] without re-encoding: the raw
/// RGB pixels go straight into the PDF stream (flate-compressed by `pdf`).
class _RgbPage extends pw.ImageProvider {
  _RgbPage(this._rgb, int w, int h)
      : super(w, h, PdfImageOrientation.topLeft, null);
  final Uint8List _rgb;

  @override
  PdfImage buildImage(pw.Context context, {int? width, int? height}) =>
      PdfImage(context.document,
          image: _rgb, width: this.width!, height: this.height!, alpha: false);
}

/// Builds the customer quote PDF. Each A4 page is drawn offscreen with
/// Flutter's text engine (correct Bangla shaping) and embedded as an image.
/// The second value is kept for the caller's "font missing" notice; always
/// true here because the font ships inside the app.
Future<(Uint8List, bool)> buildQuotePdf(Estimate e,
    {required bool isPro, CompanyProfile? company}) async {
  final pages = await renderQuotePages(e, isPro: isPro, company: company);
  final doc = pw.Document(
    title: 'Quote - ${e.customer}',
    author: 'Printing Costing Calculator',
    compress: true,
  );
  for (final p in pages) {
    final img = _RgbPage(rgbaToRgb(p.rgba), p.width, p.height);
    doc.addPage(pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: pw.EdgeInsets.zero,
      build: (_) => pw.Image(img,
          fit: pw.BoxFit.fill,
          width: PdfPageFormat.a4.width,
          height: PdfPageFormat.a4.height),
    ));
  }
  return (await doc.save(), true);
}

Future<bool> shareQuotePdf(Estimate e,
    {required bool isPro, CompanyProfile? company}) async {
  final (bytes, fontOk) =
      await buildQuotePdf(e, isPro: isPro, company: company);
  final name = 'quote_${e.customer.replaceAll(RegExp(r'[^\w]+'), '_')}.pdf';
  await Printing.sharePdf(bytes: bytes, filename: name);
  return fontOk;
}
