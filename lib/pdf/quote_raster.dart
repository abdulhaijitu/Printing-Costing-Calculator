import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';

import '../core/calculator.dart';
import '../core/company.dart';
import '../core/models.dart';
import '../l10n/strings.dart';

/// Draws the quote with Flutter's own text engine (which shapes Bangla
/// correctly, like the app's screens) onto offscreen A4 canvases and returns
/// each page as raw RGBA pixels. No WebView, no platform renderer: nothing
/// that can hang or fall back to a wrong font.

const double _dpi = 200;
const int kQuotePageW = 1654; // A4 @ 200 dpi
const int kQuotePageH = 2339;
const double _pageW = 1654;
const double _pageH = 2339;
const double _marginX = 95; // ~12 mm
const double _marginTop = 110; // ~14 mm
const double _marginBottom = 125; // ~16 mm
const String _font = 'NotoSansBengali';

const Color _ink = Color(0xFF111111);
const Color _grey = Color(0xFF777777);
const Color _rule = Color(0xFF888888);
const Color _rowRule = Color(0xFFBBBBBB);
const Color _headBg = Color(0xFFE6E6E6);
const Color _watermark = Color(0xFFD8D8D8);

double _pt(double points) => points * _dpi / 72;

class QuotePage {
  final Uint8List rgba;
  final int width;
  final int height;
  const QuotePage(this.rgba, this.width, this.height);
}

Paragraph _para(
  String text, {
  required double width,
  double size = 11.5,
  bool bold = false,
  Color color = _ink,
  TextAlign align = TextAlign.left,
}) {
  final pb = ParagraphBuilder(ParagraphStyle(
    textAlign: align,
    textDirection: TextDirection.ltr,
    fontFamily: _font,
    fontSize: _pt(size),
    height: 1.45,
  ))
    ..pushStyle(TextStyle(
      fontFamily: _font,
      fontFamilyFallback: const ['Roboto', 'sans-serif'],
      fontSize: _pt(size),
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
      color: color,
    ))
    ..addText(text);
  return pb.build()..layout(ParagraphConstraints(width: width));
}

/// Multi-page recorder: keeps the pen position and starts a new page when a
/// block will not fit above the bottom margin.
class _Pages {
  _Pages(this._decorate);
  final void Function(Canvas) _decorate;
  final List<Picture> pictures = [];
  PictureRecorder? _rec;
  Canvas? _canvas;
  double y = _marginTop;

  Canvas get canvas {
    if (_canvas == null) newPage();
    return _canvas!;
  }

  bool fits(double h) =>
      _canvas != null && y + h <= _pageH - _marginBottom;

  void newPage() {
    finish();
    _rec = PictureRecorder();
    _canvas = Canvas(_rec!, const Rect.fromLTWH(0, 0, _pageW, _pageH));
    _canvas!.drawRect(const Rect.fromLTWH(0, 0, _pageW, _pageH),
        Paint()..color = const Color(0xFFFFFFFF));
    _decorate(_canvas!);
    y = _marginTop;
  }

  void ensure(double h) {
    if (!fits(h)) newPage();
  }

  void finish() {
    final r = _rec;
    if (r != null) {
      pictures.add(r.endRecording());
      _rec = null;
      _canvas = null;
    }
  }
}

Future<Image?> _decodeLogo(String? b64) async {
  if (b64 == null || b64.isEmpty) return null;
  try {
    final codec = await instantiateImageCodec(base64Decode(b64));
    final frame = await codec.getNextFrame();
    codec.dispose();
    return frame.image;
  } catch (_) {
    return null;
  }
}

Future<List<QuotePage>> renderQuotePages(Estimate e,
    {required bool isPro, CompanyProfile? company}) async {
  final s = summarize(e.lines, e.profitPercent, e.quantity);
  final showCompany = isPro && company != null && !company.isEmpty;
  final logo = showCompany ? await _decodeLogo(company.logoBase64) : null;
  const contentW = _pageW - 2 * _marginX;

  void decorate(Canvas c) {
    if (isPro) return;
    final wm = _para('Printing Costing Calculator',
        width: _pageW,
        size: 40,
        color: _watermark,
        align: TextAlign.center);
    c.save();
    c.translate(_pageW / 2, _pageH * 0.45);
    c.rotate(-0.52);
    c.drawParagraph(wm, Offset(-wm.width / 2, -wm.height / 2));
    c.restore();
    final ft = _para('Made with Printing Costing Calculator (Free)',
        width: contentW,
        size: 8.5,
        color: _grey,
        align: TextAlign.center);
    c.drawParagraph(ft, const Offset(_marginX, _pageH - 70));
  }

  final pages = _Pages(decorate);
  final linePaint = Paint()
    ..color = _rule
    ..strokeWidth = 2;
  final rowPaint = Paint()
    ..color = _rowRule
    ..strokeWidth = 1.4;

  void text(String t,
      {double size = 11.5, bool bold = false, double gap = 0}) {
    final p = _para(t, width: contentW, size: size, bold: bold);
    pages.ensure(p.height + gap);
    pages.canvas.drawParagraph(p, Offset(_marginX, pages.y));
    pages.y += p.height + gap;
  }

  // Company header (Pro only).
  if (showCompany) {
    const logoH = 115.0;
    double textX = _marginX;
    if (logo != null) {
      final scale = logoH / logo.height;
      final w = (logo.width * scale).clamp(0.0, 290.0);
      final h = logo.height * (w / logo.width);
      pages.canvas.drawImageRect(
          logo,
          Rect.fromLTWH(0, 0, logo.width.toDouble(), logo.height.toDouble()),
          Rect.fromLTWH(_marginX, pages.y + (logoH - h) / 2, w, h),
          Paint()..filterQuality = FilterQuality.medium);
      textX += w + 28;
    }
    final lines = <Paragraph>[];
    final tw = _pageW - _marginX - textX;
    if (company.name.isNotEmpty) {
      lines.add(_para(company.name, width: tw, size: 15, bold: true));
    }
    if (company.address.isNotEmpty) {
      lines.add(_para(company.address, width: tw));
    }
    if (company.phone.isNotEmpty) {
      lines.add(_para(company.phone, width: tw));
    }
    var th = 0.0;
    for (final p in lines) {
      th += p.height;
    }
    final blockH = th > logoH || logo == null ? th : logoH;
    var ty = pages.y + (blockH - th) / 2;
    for (final p in lines) {
      pages.canvas.drawParagraph(p, Offset(textX, ty));
      ty += p.height;
    }
    pages.y += blockH + 18;
    pages.canvas.drawLine(Offset(_marginX, pages.y),
        Offset(_pageW - _marginX, pages.y), linePaint);
    pages.y += 30;
  }

  text(L10n.t('costSheet'), size: 18, bold: true, gap: 22);
  text('${L10n.t('customer')}: ${e.customer}');
  text('${L10n.t('job')}: ${e.job}');
  if (e.quantity > 0) {
    text(
        '${L10n.t('quantity')}: ${L10n.num(e.quantity.toDouble(), maxDecimals: 0)}');
  }
  text('${L10n.t('date')}: ${L10n.date(e.createdAt)}', gap: 30);

  // Table.
  const pad = 14.0;
  const cellX = 16.0;
  const col0 = 70.0;
  const col3 = 270.0;
  const flex = contentW - col0 - col3;
  const col1 = flex * 2 / 5;
  const col2 = flex - col1;
  const x0 = _marginX;
  final x1 = x0 + col0;
  final x2 = x1 + col1;
  final x3 = x2 + col2;
  final noteLabel = L10n.t('note').replaceAll(RegExp(r'\s*\(.*\)'), '');

  List<Paragraph> cells(String a, String b, String c, String d,
          {bool bold = false}) =>
      [
        _para(a, width: col0 - 2 * cellX, bold: bold, align: TextAlign.center),
        _para(b, width: col1 - 2 * cellX, bold: bold),
        _para(c, width: col2 - 2 * cellX, bold: bold),
        _para(d, width: col3 - 2 * cellX, bold: bold, align: TextAlign.right),
      ];

  double rowHeight(List<Paragraph> ps) {
    var h = 0.0;
    for (final p in ps) {
      if (p.height > h) h = p.height;
    }
    return h + 2 * pad;
  }

  void drawCells(List<Paragraph> ps, double y) {
    final xs = [x0, x1, x2, x3];
    for (var i = 0; i < 4; i++) {
      pages.canvas.drawParagraph(ps[i], Offset(xs[i] + cellX, y + pad));
    }
  }

  void drawHeader() {
    final ps = cells('#', L10n.t('section'), noteLabel, L10n.t('amount'),
        bold: true);
    final h = rowHeight(ps);
    pages.ensure(h);
    final y = pages.y;
    pages.canvas.drawRect(
        Rect.fromLTWH(x0, y, contentW, h), Paint()..color = _headBg);
    pages.canvas
        .drawLine(Offset(x0, y), Offset(x0 + contentW, y), rowPaint);
    pages.canvas.drawLine(
        Offset(x0, y + h), Offset(x0 + contentW, y + h), rowPaint);
    drawCells(ps, y);
    pages.y += h;
  }

  drawHeader();
  for (var i = 0; i < e.lines.length; i++) {
    final l = e.lines[i];
    final ps = cells(L10n.digits('${i + 1}'), L10n.section(l.section),
        l.note, L10n.num(l.amount));
    final h = rowHeight(ps);
    if (!pages.fits(h)) {
      pages.newPage();
      drawHeader();
    }
    drawCells(ps, pages.y);
    pages.y += h;
    pages.canvas.drawLine(Offset(x0, pages.y),
        Offset(x0 + contentW, pages.y), rowPaint);
  }
  pages.y += 28;

  // Totals, right-aligned block.
  const labelW = 430.0;
  const valueW = 300.0;
  const tx = _pageW - _marginX - labelW - valueW;
  void total(String label, String value, {bool strong = false}) {
    final lp = _para(label, width: labelW - 2 * cellX, bold: strong);
    final vp = _para(value,
        width: valueW - 2 * cellX, bold: strong, align: TextAlign.right);
    final h = (lp.height > vp.height ? lp.height : vp.height) + 10;
    final extra = strong ? 10.0 : 0.0;
    pages.ensure(h + extra);
    if (strong) {
      pages.canvas.drawLine(Offset(tx, pages.y),
          Offset(tx + labelW + valueW, pages.y), linePaint);
      pages.y += extra;
    }
    pages.canvas.drawParagraph(lp, Offset(tx + cellX, pages.y + 5));
    pages.canvas
        .drawParagraph(vp, Offset(tx + labelW + cellX, pages.y + 5));
    pages.y += h;
  }

  total(L10n.t('totalCost'), L10n.money(s.total));
  total('${L10n.t('profitAmt')} (${L10n.num(e.profitPercent)}%)',
      L10n.money(s.profit));
  total(L10n.t('custPrice'), L10n.money(s.price), strong: true);
  if (s.perUnit != null) {
    total(L10n.t('perUnit'), L10n.perUnit(s.perUnit!));
  }

  pages.finish();
  logo?.dispose();

  final out = <QuotePage>[];
  for (final pic in pages.pictures) {
    final img = await pic.toImage(kQuotePageW, kQuotePageH);
    final bd = await img.toByteData(format: ImageByteFormat.rawRgba);
    img.dispose();
    pic.dispose();
    if (bd == null) continue;
    out.add(QuotePage(bd.buffer.asUint8List(), kQuotePageW, kQuotePageH));
  }
  return out;
}

/// RGBA -> RGB (the page is fully opaque; the PDF needs no alpha channel).
Uint8List rgbaToRgb(Uint8List rgba) {
  final n = rgba.length ~/ 4;
  final out = Uint8List(n * 3);
  var o = 0;
  for (var i = 0; i < rgba.length; i += 4) {
    out[o++] = rgba[i];
    out[o++] = rgba[i + 1];
    out[o++] = rgba[i + 2];
  }
  return out;
}
