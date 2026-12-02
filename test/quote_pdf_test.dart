import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:printing_costing_calculator/core/company.dart';
import 'package:printing_costing_calculator/core/models.dart';
import 'package:printing_costing_calculator/l10n/strings.dart';
import 'package:printing_costing_calculator/pdf/quote_pdf.dart';
import 'package:printing_costing_calculator/pdf/quote_raster.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Estimate make(int rows) => Estimate(
        customer: 'রহমান প্রেস',
        job: 'ভিজিটিং কার্ড',
        quantity: 5000,
        profitPercent: 20,
        createdAt: DateTime(2026, 12, 2),
        lines: [
          for (var i = 0; i < rows; i++)
            CostLine(
                section: i.isEven ? 'plate' : 'paper',
                note: 'আর্ট কার্ড 300gsm, লাইন ${i + 1}',
                amount: 1200.0 + i),
        ],
      );

  test('renders one opaque A4 page for a short Bangla quote', () async {
    L10n.bn = true;
    final pages = await renderQuotePages(make(2), isPro: false);
    expect(pages.length, 1);
    final p = pages.first;
    expect(p.width, kQuotePageW);
    expect(p.height, kQuotePageH);
    expect(p.rgba.length, kQuotePageW * kQuotePageH * 4);
    // Fully opaque; a white background with something drawn on it.
    expect(p.rgba[3], 255);
    expect(p.rgba.any((b) => b < 200), isTrue);
  });

  test('long quotes paginate and the PDF has one page per image', () async {
    L10n.bn = false;
    final pages = await renderQuotePages(make(60),
        isPro: true,
        company: const CompanyProfile(
            name: 'Creation Printers', address: 'Kataban', phone: '017'));
    expect(pages.length, greaterThan(1));
    final (bytes, ok) = await buildQuotePdf(make(60), isPro: false);
    expect(ok, isTrue);
    final head = String.fromCharCodes(bytes.take(5));
    expect(head, '%PDF-');
    final text = String.fromCharCodes(bytes);
    expect(text, contains('/Count ${pages.length}'));
  });

  test('rgbaToRgb drops the alpha byte', () {
    final rgb = rgbaToRgb(Uint8List.fromList([1, 2, 3, 255, 4, 5, 6, 255]));
    expect(rgb, [1, 2, 3, 4, 5, 6]);
  });
}
