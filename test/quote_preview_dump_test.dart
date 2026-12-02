// Not a real test: writes a sample quote PDF to QUOTE_DUMP (an absolute path)
// so the layout and Bangla shaping can be eyeballed on the desktop.
// Run: flutter test test/quote_preview_dump_test.dart --dart-define=QUOTE_DUMP=<path>
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:printing_costing_calculator/core/company.dart';
import 'package:printing_costing_calculator/core/models.dart';
import 'package:printing_costing_calculator/l10n/strings.dart';
import 'package:printing_costing_calculator/pdf/quote_pdf.dart';

const _dump = String.fromEnvironment('QUOTE_DUMP');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('dump sample quote PDFs', () async {
    if (_dump.isEmpty) return;
    final loader = FontLoader('NotoSansBengali')
      ..addFont(rootBundle.load('assets/fonts/NotoSansBengali-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/NotoSansBengali-Bold.ttf'));
    await loader.load();

    final e = Estimate(
      customer: 'রহমান প্রিন্টিং প্রেস',
      job: 'ভিজিটিং কার্ড, ৪ কালার',
      quantity: 5000,
      profitPercent: 20,
      createdAt: DateTime(2026, 12, 2),
      lines: const [
        CostLine(section: 'plate', note: '৪টি প্লেট', amount: 1200),
        CostLine(section: 'paper', note: 'আর্ট কার্ড 300gsm', amount: 3750),
        CostLine(section: 'printing', note: 'যুক্তাক্ষর: ক্ষ জ্ঞ ত্র', amount: 1500),
        CostLine(section: 'lamination', note: '', amount: 900),
      ],
    );
    L10n.bn = true;
    final (free, _) = await buildQuotePdf(e, isPro: false);
    await File('$_dump/quote_free_bn.pdf').writeAsBytes(free);
    final (pro, _) = await buildQuotePdf(e,
        isPro: true,
        company: const CompanyProfile(
            name: 'ক্রিয়েশন প্রিন্টার্স',
            address: 'কাঁটাবন, ঢাকা-১২০৫',
            phone: '০১৭১১-০০০০০০'));
    await File('$_dump/quote_pro_bn.pdf').writeAsBytes(pro);
  }, timeout: const Timeout(Duration(minutes: 2)));
}
