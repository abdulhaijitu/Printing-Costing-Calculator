import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../core/calculator.dart';
import '../core/company.dart';
import '../core/models.dart';
import '../l10n/strings.dart';

/// Builds the customer quote PDF. Returns bytes and whether the Bangla font loaded.
Future<(Uint8List, bool)> buildQuotePdf(Estimate e,
    {required bool isPro, CompanyProfile? company}) async {
  pw.Font? base;
  pw.Font? bold;
  var fontOk = true;
  // The font ships inside the app (assets/fonts): the app has no internet
  // access, so it must never depend on a download here.
  try {
    base = pw.Font.ttf(
        await rootBundle.load('assets/fonts/NotoSansBengali-Regular.ttf'));
    bold = pw.Font.ttf(
        await rootBundle.load('assets/fonts/NotoSansBengali-Bold.ttf'));
  } catch (_) {
    fontOk = false;
  }

  final s = summarize(e.lines, e.profitPercent, e.quantity);
  final doc = pw.Document(
    theme: (base != null && bold != null)
        ? pw.ThemeData.withFont(base: base, bold: bold)
        : null,
  );

  pw.Widget cell(String t, {bool b = false, pw.Alignment a = pw.Alignment.centerLeft}) =>
      pw.Container(
        alignment: a,
        padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
        child: pw.Text(t,
            style: pw.TextStyle(
                fontWeight: b ? pw.FontWeight.bold : pw.FontWeight.normal)),
      );

  const right = pw.Alignment.centerRight;
  const border = pw.TableBorder(
    horizontalInside: pw.BorderSide(width: 0.5, color: PdfColors.grey500),
    bottom: pw.BorderSide(width: 0.5, color: PdfColors.grey500),
    top: pw.BorderSide(width: 0.5, color: PdfColors.grey500),
  );

  final rows = <pw.TableRow>[
    pw.TableRow(
      decoration: const pw.BoxDecoration(color: PdfColors.grey300),
      children: [
        cell('#', b: true),
        cell(L10n.t('section'), b: true),
        cell(L10n.t('note').replaceAll(RegExp(r'\s*\(.*\)'), ''), b: true),
        cell(L10n.t('amount'), b: true, a: right),
      ],
    ),
    for (var i = 0; i < e.lines.length; i++)
      pw.TableRow(children: [
        cell(L10n.digits('${i + 1}')),
        cell(L10n.section(e.lines[i].section)),
        cell(e.lines[i].note),
        cell(L10n.num(e.lines[i].amount), a: right),
      ]),
  ];

  pw.Widget totalRow(String label, String value, {bool strong = false}) =>
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 2),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.end,
          children: [
            pw.SizedBox(
                width: 150,
                child: pw.Text(label,
                    style: pw.TextStyle(
                        fontWeight:
                            strong ? pw.FontWeight.bold : pw.FontWeight.normal))),
            pw.SizedBox(
                width: 110,
                child: pw.Text(value,
                    textAlign: pw.TextAlign.right,
                    style: pw.TextStyle(
                        fontWeight:
                            strong ? pw.FontWeight.bold : pw.FontWeight.normal))),
          ],
        ),
      );

  final showCompany = isPro && company != null && !company.isEmpty;
  pw.MemoryImage? logo;
  if (showCompany && company.logoBase64 != null) {
    try {
      logo = pw.MemoryImage(base64Decode(company.logoBase64!));
    } catch (_) {
      logo = null;
    }
  }

  doc.addPage(pw.MultiPage(
    pageTheme: pw.PageTheme(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      theme: (base != null && bold != null)
          ? pw.ThemeData.withFont(base: base, bold: bold)
          : null,
      buildBackground: isPro
          ? null
          : (_) => pw.FullPage(
                ignoreMargins: true,
                child: pw.Center(
                  child: pw.Transform.rotate(
                    angle: 0.6,
                    child: pw.Text('Printing Costing Calculator',
                        style: const pw.TextStyle(
                            fontSize: 44, color: PdfColors.grey300)),
                  ),
                ),
              ),
    ),
    footer: isPro
        ? null
        : (_) => pw.Center(
              child: pw.Text('Made with Printing Costing Calculator (Free)',
                  style: const pw.TextStyle(
                      fontSize: 9, color: PdfColors.grey600)),
            ),
    build: (_) => [
      if (showCompany) ...[
        pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.center, children: [
          if (logo != null)
            pw.Padding(
              padding: const pw.EdgeInsets.only(right: 12),
              child: pw.Image(logo, height: 54),
            ),
          pw.Expanded(
            child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  if (company.name.isNotEmpty)
                    pw.Text(company.name,
                        style: pw.TextStyle(
                            fontSize: 16, fontWeight: pw.FontWeight.bold)),
                  if (company.address.isNotEmpty) pw.Text(company.address),
                  if (company.phone.isNotEmpty) pw.Text(company.phone),
                ]),
          ),
        ]),
        pw.Divider(),
        pw.SizedBox(height: 6),
      ],
      pw.Text(L10n.t('costSheet'),
          style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 12),
      pw.Text('${L10n.t('customer')}: ${e.customer}'),
      pw.Text('${L10n.t('job')}: ${e.job}'),
      if (e.quantity > 0)
        pw.Text('${L10n.t('quantity')}: ${L10n.num(e.quantity.toDouble(), maxDecimals: 0)}'),
      pw.Text('${L10n.t('date')}: ${L10n.date(e.createdAt)}'),
      pw.SizedBox(height: 14),
      pw.Table(
        border: border,
        columnWidths: const {
          0: pw.FixedColumnWidth(28),
          1: pw.FlexColumnWidth(2),
          2: pw.FlexColumnWidth(3),
          3: pw.FixedColumnWidth(90),
        },
        children: rows,
      ),
      pw.SizedBox(height: 12),
      totalRow(L10n.t('totalCost'), L10n.money(s.total)),
      totalRow('${L10n.t('profitAmt')} (${L10n.num(e.profitPercent)}%)',
          L10n.money(s.profit)),
      pw.Divider(),
      totalRow(L10n.t('custPrice'), L10n.money(s.price), strong: true),
      if (s.perUnit != null)
        totalRow(L10n.t('perUnit'), L10n.perUnit(s.perUnit!)),
    ],
  ));

  return (await doc.save(), fontOk);
}

Future<bool> shareQuotePdf(Estimate e,
    {required bool isPro, CompanyProfile? company}) async {
  final (bytes, fontOk) =
      await buildQuotePdf(e, isPro: isPro, company: company);
  final name = 'quote_${e.customer.replaceAll(RegExp(r'[^\w]+'), '_')}.pdf';
  await Printing.sharePdf(bytes: bytes, filename: name);
  return fontOk;
}
