/// Editable rate card. Defaults come from the standard rate card.
const List<String> kMachines = ['GTO', 'Demy', 'AMO', 'Double Demy'];
const List<String> kLamTypes = ['glue', 'matte', 'spotuv'];

/// A paper the user buys often, with its price per ream or per sheet.
class PaperRate {
  final String name;
  final double rate;
  final bool perReam;

  const PaperRate({required this.name, required this.rate, this.perReam = true});

  Map<String, dynamic> toJson() =>
      {'name': name, 'rate': rate, 'perReam': perReam};

  static PaperRate? fromJson(dynamic j) {
    if (j is! Map) return null;
    final name = (j['name'] as String? ?? '').trim();
    final rate = j['rate'];
    if (name.isEmpty || rate is! num) return null;
    return PaperRate(
        name: name, rate: rate.toDouble(), perReam: j['perReam'] != false);
  }
}

class Rates {
  final Map<String, double> plate; // per plate
  final Map<String, double> printingMin; // minimum charge per plate
  final Map<String, double> printingPerThousand; // per 1000 impressions
  final Map<String, double> lamination; // per square inch
  final List<PaperRate> papers; // user-managed, empty by default

  const Rates({
    required this.plate,
    required this.printingMin,
    required this.printingPerThousand,
    required this.lamination,
    this.papers = const [],
  });

  Rates copyWith({List<PaperRate>? papers}) => Rates(
        plate: plate,
        printingMin: printingMin,
        printingPerThousand: printingPerThousand,
        lamination: lamination,
        papers: papers ?? this.papers,
      );

  factory Rates.defaults() => Rates(
        plate: {'GTO': 120, 'Demy': 230, 'AMO': 230, 'Double Demy': 430},
        printingMin: {'GTO': 225, 'Demy': 300, 'AMO': 400, 'Double Demy': 450},
        printingPerThousand: {
          'GTO': 150,
          'Demy': 200,
          'AMO': 200,
          'Double Demy': 200
        },
        lamination: {'glue': 0.003, 'matte': 0.004, 'spotuv': 0.01},
      );

  Map<String, dynamic> toJson() => {
        'plate': plate,
        'printingMin': printingMin,
        'printingPerThousand': printingPerThousand,
        'lamination': lamination,
        'papers': papers.map((p) => p.toJson()).toList(),
      };

  factory Rates.fromJson(Map<String, dynamic> j) {
    final d = Rates.defaults();
    Map<String, double> merge(Map<String, double> base, dynamic src) {
      final out = Map<String, double>.from(base);
      if (src is Map) {
        src.forEach((k, v) {
          if (v is num) out[k.toString()] = v.toDouble();
        });
      }
      return out;
    }

    return Rates(
      plate: merge(d.plate, j['plate']),
      printingMin: merge(d.printingMin, j['printingMin']),
      printingPerThousand:
          merge(d.printingPerThousand, j['printingPerThousand']),
      lamination: merge(d.lamination, j['lamination']),
      papers: [
        for (final p in (j['papers'] as List?) ?? const [])
          if (PaperRate.fromJson(p) case final pr?) pr,
      ],
    );
  }
}
