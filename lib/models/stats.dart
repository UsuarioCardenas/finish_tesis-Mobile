class Stats {
  final int ticketsActive;
  final int ticketsUsedThisMonth;
  final String ahorroTotal;
  final String percentBetter;

  Stats({
    required this.ticketsActive,
    required this.ticketsUsedThisMonth,
    required this.ahorroTotal,
    required this.percentBetter,
  });

  factory Stats.fromJson(Map<String, dynamic> json) => Stats(
    ticketsActive: json['ticketsActive'] ?? 0,
    ticketsUsedThisMonth: json['ticketsUsedThisMonth'] ?? 0,
    ahorroTotal: json['ahorroTotal'] ?? 'S/ 0',
    percentBetter: json['percentBetter'] ?? '',
  );

  Map<String, dynamic> toJson() => {
    'ticketsActive': ticketsActive,
    'ticketsUsedThisMonth': ticketsUsedThisMonth,
    'ahorroTotal': ahorroTotal,
    'percentBetter': percentBetter,
  };
}
