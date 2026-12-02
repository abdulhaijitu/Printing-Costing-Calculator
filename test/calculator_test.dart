import 'package:flutter_test/flutter_test.dart';
import 'package:printing_costing_calculator/core/calculator.dart';
import 'package:printing_costing_calculator/core/models.dart';
import 'package:printing_costing_calculator/core/rates.dart';

void main() {
  final r = Rates.defaults();

  test('skill example: visiting card totals', () {
    final lines = [
      const CostLine(section: 'design', amount: 500),
      const CostLine(section: 'plate', amount: 800),
      const CostLine(section: 'paper', amount: 1200),
      const CostLine(section: 'printing', amount: 1500),
      const CostLine(section: 'lamination', amount: 600),
      const CostLine(section: 'cutting', amount: 300),
    ];
    final s = summarize(lines, 20, 1000);
    expect(s.total, 4900);
    expect(s.profit, 980);
    expect(s.price, 5880);
    expect(s.perUnit, closeTo(5.88, 1e-9));
  });

  test('no quantity -> no per unit price', () {
    expect(summarize(const [], 20, 0).perUnit, isNull);
  });

  test('plate cost', () {
    expect(plateCost(r, 'GTO', 4), 480);
    expect(plateCost(r, 'Double Demy', 2), 860);
  });

  test('printing uses higher of minimum and per-thousand', () {
    // GTO, 4 plates, 1000 qty: min 900 vs 600 -> 900
    expect(printingCost(r, 'GTO', 4, 1000), 900);
    // GTO, 4 plates, 10000 qty: min 900 vs 6000 -> 6000
    expect(printingCost(r, 'GTO', 4, 10000), 6000);
  });

  test('lamination', () {
    // 3 x 2 in, matte 0.004, 1000 pcs = 24
    expect(laminationCost(0.004, 3, 2, 1000), 24);
  });

  test('paper with wastage', () {
    expect(paperCost(5000, 2, wastagePercent: 10), 11000);
  });

  test('parseNum handles bangla digits, blanks and bad input', () {
    expect(parseNum('১,২৫০'), 1250);
    expect(parseNum(''), isNull);
    expect(parseNum('abc'), isNull);
    expect(parseNum('-5'), isNull);
    expect(parseNum('1e12'), isNull);
    expect(parseNum('0'), 0);
  });

  test('negative or NaN amounts are ignored', () {
    final s = summarize(const [
      CostLine(section: 'design', amount: -100),
      CostLine(section: 'plate', amount: 100),
    ], 10, 1);
    expect(s.total, 100);
  });

  test('estimate json round trip', () {
    final e = Estimate(
      customer: 'রহিম',
      job: 'Card',
      quantity: 500,
      profitPercent: 15,
      createdAt: DateTime(2026, 1, 1),
      lines: const [CostLine(section: 'paper', note: '300gsm', amount: 99.5)],
    );
    final back = Estimate.fromJson(1, e.toJson());
    expect(back.customer, 'রহিম');
    expect(back.lines.single.amount, 99.5);
    expect(back.profitPercent, 15);
  });
}
