import 'models.dart';
import 'rates.dart';

/// Pure Dart calculation engine (unit-testable, no Flutter).

const double kMaxValue = 1e9; // guard against absurd numbers
const int kSheetsPerReam = 500;

double round2(double v) => (v * 100).roundToDouble() / 100;

double _safe(double v) {
  if (v.isNaN || v.isInfinite || v < 0) return 0;
  return v > kMaxValue ? kMaxValue : v;
}

/// Converts Bangla digits to ASCII so users can type in either.
String normalizeDigits(String s) {
  const bn = '০১২৩৪৫৬৭৮৯';
  final b = StringBuffer();
  for (final r in s.runes) {
    final c = String.fromCharCode(r);
    final i = bn.indexOf(c);
    b.write(i >= 0 ? '$i' : c);
  }
  return b.toString().replaceAll(',', '').replaceAll('٫', '.').trim();
}

/// Returns null for empty / invalid / negative / too large input.
double? parseNum(String? s) {
  if (s == null) return null;
  final v = double.tryParse(normalizeDigits(s));
  if (v == null || v.isNaN || v.isInfinite || v < 0 || v > kMaxValue) {
    return null;
  }
  return v;
}

double plateCost(Rates r, String machine, int plates) =>
    round2(_safe((r.plate[machine] ?? 0) * plates));

/// Printing is billed at whichever is higher: the minimum charge or the
/// per-thousand-impressions rate (impressions = plates x quantity).
double printingMinCost(Rates r, String machine, int plates) =>
    _safe((r.printingMin[machine] ?? 0) * plates);

double printingPerThousandCost(Rates r, String machine, int plates, int qty) =>
    _safe((r.printingPerThousand[machine] ?? 0) * plates * qty / 1000);

double printingCost(Rates r, String machine, int plates, int qty) {
  final a = printingMinCost(r, machine, plates);
  final b = printingPerThousandCost(r, machine, plates, qty);
  return round2(a > b ? a : b);
}

/// Lamination = width x height (sq inch) x rate x quantity.
double laminationCost(double ratePerSqIn, double w, double h, int qty) =>
    round2(_safe(w * h * ratePerSqIn * qty));

/// Paper = rate x units x (1 + wastage%). Units = reams or sheets.
double paperCost(double unitRate, double units, {double wastagePercent = 0}) =>
    round2(_safe(unitRate * units * (1 + wastagePercent / 100)));

/// [profit] is a percentage of the total cost, or a fixed taka amount when
/// [fixed] is true.
CostSummary summarize(List<CostLine> lines, double profit, int quantity,
    {bool fixed = false}) {
  double total = 0;
  for (final l in lines) {
    total += _safe(l.amount);
  }
  total = round2(total);
  final profitAmt =
      fixed ? round2(_safe(profit)) : round2(total * _safe(profit) / 100);
  final price = round2(total + profitAmt);
  final perUnit = quantity > 0 ? price / quantity : null;
  return CostSummary(total, profitAmt, price, perUnit);
}

CostSummary summarizeEstimate(Estimate e) =>
    summarize(e.lines, e.profitPercent, e.quantity, fixed: e.profitFixed);
