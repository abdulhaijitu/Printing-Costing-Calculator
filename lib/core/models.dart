/// One cost line item (a section can appear many times in a job).
class CostLine {
  final String section; // key from kSections
  final String note;
  final double amount;

  const CostLine({required this.section, this.note = '', required this.amount});

  Map<String, dynamic> toJson() =>
      {'section': section, 'note': note, 'amount': amount};

  factory CostLine.fromJson(Map<String, dynamic> j) => CostLine(
        section: j['section'] as String? ?? 'others',
        note: j['note'] as String? ?? '',
        amount: (j['amount'] as num?)?.toDouble() ?? 0,
      );
}

class Estimate {
  final int? id;
  final String customer;
  final String job;
  final int quantity;
  final List<CostLine> lines;
  final double profitPercent;
  final DateTime createdAt;

  const Estimate({
    this.id,
    required this.customer,
    required this.job,
    required this.quantity,
    required this.lines,
    required this.profitPercent,
    required this.createdAt,
  });

  Estimate copyWith({
    int? id,
    String? customer,
    String? job,
    int? quantity,
    List<CostLine>? lines,
    double? profitPercent,
  }) =>
      Estimate(
        id: id ?? this.id,
        customer: customer ?? this.customer,
        job: job ?? this.job,
        quantity: quantity ?? this.quantity,
        lines: lines ?? this.lines,
        profitPercent: profitPercent ?? this.profitPercent,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'customer': customer,
        'job': job,
        'quantity': quantity,
        'profitPercent': profitPercent,
        'createdAt': createdAt.toIso8601String(),
        'lines': lines.map((l) => l.toJson()).toList(),
      };

  factory Estimate.fromJson(int id, Map<String, dynamic> j) => Estimate(
        id: id,
        customer: j['customer'] as String? ?? '',
        job: j['job'] as String? ?? '',
        quantity: (j['quantity'] as num?)?.toInt() ?? 0,
        profitPercent: (j['profitPercent'] as num?)?.toDouble() ?? 0,
        createdAt:
            DateTime.tryParse(j['createdAt'] as String? ?? '') ?? DateTime.now(),
        lines: ((j['lines'] as List?) ?? [])
            .map((e) => CostLine.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}

class CostSummary {
  final double total;
  final double profit;
  final double price;
  final double? perUnit;
  const CostSummary(this.total, this.profit, this.price, this.perUnit);
}
