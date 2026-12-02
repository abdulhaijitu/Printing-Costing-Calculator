import 'dart:convert';

import '../core/calculator.dart';
import '../core/company.dart';
import '../core/models.dart';
import '../l10n/strings.dart';

/// The quote as a self-contained HTML page. The PDF is rendered from this by
/// the platform's HTML engine (Android WebView), which shapes Bangla
/// correctly; the pure-Dart `pdf` package cannot do complex-script shaping.
String quoteHtml(
  Estimate e, {
  required bool isPro,
  CompanyProfile? company,
  String? fontRegularB64,
  String? fontBoldB64,
}) {
  final s = summarize(e.lines, e.profitPercent, e.quantity);
  final showCompany = isPro && company != null && !company.isEmpty;
  final esc = const HtmlEscape().convert;

  final font = StringBuffer();
  if (fontRegularB64 != null) {
    font.write("@font-face{font-family:'NSB';font-weight:400;src:url(data:font/ttf;base64,$fontRegularB64) format('truetype');}");
  }
  if (fontBoldB64 != null) {
    font.write("@font-face{font-family:'NSB';font-weight:700;src:url(data:font/ttf;base64,$fontBoldB64) format('truetype');}");
  }

  final rows = StringBuffer();
  for (var i = 0; i < e.lines.length; i++) {
    final l = e.lines[i];
    rows.write('<tr><td class="c">${esc(L10n.digits('${i + 1}'))}</td>'
        '<td>${esc(L10n.section(l.section))}</td>'
        '<td>${esc(l.note)}</td>'
        '<td class="r">${esc(L10n.num(l.amount))}</td></tr>');
  }

  String total(String label, String value, {bool strong = false}) =>
      '<tr${strong ? ' class="strong"' : ''}><td>${esc(label)}</td><td class="r">${esc(value)}</td></tr>';

  final header = StringBuffer();
  if (showCompany) {
    header.write('<div class="co">');
    if (company.logoBase64 != null && company.logoBase64!.isNotEmpty) {
      header.write('<img src="data:image/png;base64,${company.logoBase64}" alt="">');
    }
    header.write('<div>');
    if (company.name.isNotEmpty) header.write('<div class="name">${esc(company.name)}</div>');
    if (company.address.isNotEmpty) header.write('<div>${esc(company.address)}</div>');
    if (company.phone.isNotEmpty) header.write('<div>${esc(company.phone)}</div>');
    header.write('</div></div><hr>');
  }

  final noteLabel = L10n.t('note').replaceAll(RegExp(r'\s*\(.*\)'), '');

  return '''<!DOCTYPE html><html lang="${L10n.bn ? 'bn' : 'en'}"><head><meta charset="utf-8">
<style>
$font
@page{size:A4;margin:14mm 12mm 16mm;}
html,body{margin:0;padding:0;}
body{font-family:'NSB','Noto Sans Bengali','Hind Siliguri',sans-serif;font-size:11.5pt;color:#111;line-height:1.5;}
.co{display:flex;align-items:center;gap:12px;margin-bottom:6px;}
.co img{height:54px;width:auto;max-width:140px;object-fit:contain;}
.co .name{font-size:15pt;font-weight:700;}
hr{border:0;border-top:1px solid #888;margin:6px 0 12px;}
h1{font-size:18pt;font-weight:700;margin:0 0 10px;}
.meta div{margin:0;}
table{width:100%;border-collapse:collapse;margin-top:12px;}
th,td{padding:5px 6px;vertical-align:top;}
thead th{background:#e6e6e6;text-align:left;border-top:.5pt solid #999;border-bottom:.5pt solid #999;font-weight:700;}
tbody td{border-bottom:.5pt solid #bbb;}
td.r,th.r{text-align:right;white-space:nowrap;}
td.c{text-align:center;width:22px;}
.tot{width:auto;margin:10px 0 0 auto;}
.tot td{padding:2px 6px;border:0;}
.tot td:first-child{min-width:150px;}
.tot td.r{min-width:100px;}
.tot tr.strong td{font-weight:700;border-top:1px solid #888;padding-top:6px;}
.wm{position:fixed;top:42%;left:0;right:0;text-align:center;font-size:40pt;color:#d8d8d8;transform:rotate(-30deg);font-family:sans-serif;z-index:-1;}
.ft{position:fixed;bottom:4mm;left:0;right:0;text-align:center;font-size:8.5pt;color:#777;font-family:sans-serif;}
</style></head><body>
${isPro ? '' : '<div class="wm">Printing Costing Calculator</div><div class="ft">Made with Printing Costing Calculator (Free)</div>'}
$header
<h1>${esc(L10n.t('costSheet'))}</h1>
<div class="meta">
<div>${esc(L10n.t('customer'))}: ${esc(e.customer)}</div>
<div>${esc(L10n.t('job'))}: ${esc(e.job)}</div>
${e.quantity > 0 ? '<div>${esc(L10n.t('quantity'))}: ${esc(L10n.num(e.quantity.toDouble(), maxDecimals: 0))}</div>' : ''}
<div>${esc(L10n.t('date'))}: ${esc(L10n.date(e.createdAt))}</div>
</div>
<table><thead><tr><th class="c">#</th><th>${esc(L10n.t('section'))}</th><th>${esc(noteLabel)}</th><th class="r">${esc(L10n.t('amount'))}</th></tr></thead>
<tbody>$rows</tbody></table>
<table class="tot">
${total(L10n.t('totalCost'), L10n.money(s.total))}
${total('${L10n.t('profitAmt')} (${L10n.num(e.profitPercent)}%)', L10n.money(s.profit))}
${total(L10n.t('custPrice'), L10n.money(s.price), strong: true)}
${s.perUnit != null ? total(L10n.t('perUnit'), L10n.perUnit(s.perUnit!)) : ''}
</table>
</body></html>''';
}
