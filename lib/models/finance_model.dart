class FinanceModel {
  final double income;
  final double rent;
  final double food;
  final double transport;
  final double utilities;
  final double other;
  final double emergencyFundCurrent;

  const FinanceModel({
    required this.income,
    required this.rent,
    required this.food,
    required this.transport,
    required this.utilities,
    required this.other,
    required this.emergencyFundCurrent,
  });

  double get totalExpenses => rent + food + transport + utilities + other;
  double get freeMoney => income - totalExpenses;
  double get emergencyFundTarget => totalExpenses * 6;
  double get emergencyFundTopUp =>
      (emergencyFundTarget - emergencyFundCurrent).clamp(0, double.infinity);

  List<Map<String, dynamic>> get expenseBreakdown => [
        {'name': 'Rent', 'amount': rent},
        {'name': 'Food', 'amount': food},
        {'name': 'Transport', 'amount': transport},
        {'name': 'Utilities', 'amount': utilities},
        {'name': 'Other', 'amount': other},
      ];

  factory FinanceModel.fromJson(Map<String, dynamic> json) => FinanceModel(
        income: (json['income'] as num).toDouble(),
        rent: (json['rent'] as num).toDouble(),
        food: (json['food'] as num).toDouble(),
        transport: (json['transport'] as num).toDouble(),
        utilities: (json['utilities'] as num).toDouble(),
        other: (json['other'] as num).toDouble(),
        emergencyFundCurrent:
            (json['emergencyFundCurrent'] as num).toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'income': income,
        'rent': rent,
        'food': food,
        'transport': transport,
        'utilities': utilities,
        'other': other,
        'emergencyFundCurrent': emergencyFundCurrent,
      };

  FinanceModel copyWith({
    double? income,
    double? rent,
    double? food,
    double? transport,
    double? utilities,
    double? other,
    double? emergencyFundCurrent,
  }) =>
      FinanceModel(
        income: income ?? this.income,
        rent: rent ?? this.rent,
        food: food ?? this.food,
        transport: transport ?? this.transport,
        utilities: utilities ?? this.utilities,
        other: other ?? this.other,
        emergencyFundCurrent:
            emergencyFundCurrent ?? this.emergencyFundCurrent,
      );

  static const FinanceModel mockData = FinanceModel(
    income: 15000,
    rent: 4000,
    food: 2500,
    transport: 1500,
    utilities: 1000,
    other: 1000,
    emergencyFundCurrent: 8000,
  );
}
