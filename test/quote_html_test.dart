import 'package:flutter_test/flutter_test.dart';
import 'package:printing_costing_calculator/core/company.dart';
import 'package:printing_costing_calculator/core/models.dart';
import 'package:printing_costing_calculator/l10n/strings.dart';
import 'package:printing_costing_calculator/pdf/quote_html.dart';

void main() {
  final e = Estimate(
    customer: 'রহমান <প্রেস>',
    job: 'ভিজিটিং কার্ড',
    quantity: 5000,
    profitPercent: 20,
    createdAt: DateTime(2026, 12, 2),
    lines: const [
      CostLine(section: 'plate', note: '৪টি', amount: 1200),
      CostLine(section: 'paper', note: 'আর্ট কার্ড 300gsm', amount: 3750),
    ],
  );

  test('Bangla quote keeps text as plain Unicode and escapes HTML', () {
    L10n.bn = true;
    final h = quoteHtml(e, isPro: false, fontRegularB64: 'AAAA');
    expect(h, contains('প্রিন্টিং কস্টিং শিট'));
    expect(h, contains('রহমান &lt;প্রেস&gt;')); // escaped, not raw
    expect(h, contains('৳ ৪,৯৫০')); // total cost
    expect(h, contains("font-family:'NSB'"));
    expect(h, contains('class="wm"')); // free watermark
    expect(h, isNot(contains('class="co"'))); // no company block on free
  });

  test('Pro with company shows header and no watermark', () {
    L10n.bn = false;
    final h = quoteHtml(e,
        isPro: true,
        company: const CompanyProfile(
            name: 'Creation Printers', address: 'Kataban', phone: '017'));
    expect(h, contains('Creation Printers'));
    expect(h, contains('class="co"'));
    expect(h, isNot(contains('class="wm"')));
    expect(h, contains('PRINTING COST SHEET'));
  });
}
