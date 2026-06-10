class GoalModel {
  final String id;
  final String name;
  final double targetAmount;
  final double currentSavings;
  final DateTime deadline;

  const GoalModel({
    required this.id,
    required this.name,
    required this.targetAmount,
    required this.currentSavings,
    required this.deadline,
  });

  double get progressPercent =>
      (currentSavings / targetAmount).clamp(0.0, 1.0);

  double get remaining =>
      (targetAmount - currentSavings).clamp(0.0, double.infinity);

  int get monthsRemaining {
    final now = DateTime.now();
    final months =
        (deadline.year - now.year) * 12 + (deadline.month - now.month);
    return months.clamp(1, 9999);
  }

  double get monthlyContribution => remaining / monthsRemaining;

  factory GoalModel.fromJson(Map<String, dynamic> json) => GoalModel(
        id: json['id'] as String,
        name: json['name'] as String,
        targetAmount: (json['targetAmount'] as num).toDouble(),
        currentSavings: (json['currentSavings'] as num).toDouble(),
        deadline: DateTime.parse(json['deadline'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'targetAmount': targetAmount,
        'currentSavings': currentSavings,
        'deadline': deadline.toIso8601String(),
      };

  GoalModel copyWith({
    String? name,
    double? targetAmount,
    double? currentSavings,
    DateTime? deadline,
  }) =>
      GoalModel(
        id: id,
        name: name ?? this.name,
        targetAmount: targetAmount ?? this.targetAmount,
        currentSavings: currentSavings ?? this.currentSavings,
        deadline: deadline ?? this.deadline,
      );
}
