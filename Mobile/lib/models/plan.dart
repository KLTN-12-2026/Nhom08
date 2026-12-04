// lib/models/plan.dart
class Plan {
  final int? id;
  final int? budgetInput;
  final int totalEstimated;
  final int? actualCost;
  final List<int> activities;
  final List<dynamic> places;
  final int placeCount;
  final bool isWithinBudget;
  final double budgetEfficiency;
  final bool isSaved;
  final DateTime? scheduledAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<String>? dateTips;

  Plan({
    this.id,
    this.budgetInput,
    required this.totalEstimated,
    this.actualCost,
    required this.activities,
    required this.places,
    required this.placeCount,
    required this.isWithinBudget,
    required this.budgetEfficiency,
    required this.isSaved,
    this.scheduledAt,
    this.createdAt,
    this.updatedAt,
    this.dateTips,
  });

  factory Plan.fromJson(Map<String, dynamic> json) {
    return Plan(
      id: json['id'] as int?,
      budgetInput: json['budget_input'] as int?,
      totalEstimated: json['total_estimated'] as int? ?? 0,
      actualCost: json['actual_cost'] as int?,
      activities: (json['activities'] as List<dynamic>?)
              ?.map((e) => e as int)
              .toList() ??
          [],
      places: (json['places'] as List<dynamic>?) ?? [],
      placeCount: json['place_count'] as int? ?? 0,
      isWithinBudget: json['is_within_budget'] as bool? ?? true,
      budgetEfficiency: (json['budget_efficiency'] as num?)?.toDouble() ?? 0.0,
      isSaved: json['is_saved'] as bool? ?? false,
      scheduledAt: json['scheduled_at'] != null
          ? DateTime.parse(json['scheduled_at'] as String)
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
      dateTips: (json['date_tips'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'budget_input': budgetInput,
      'total_estimated': totalEstimated,
      'actual_cost': actualCost,
      'activities': activities,
      'places': places,
      'place_count': placeCount,
      'is_within_budget': isWithinBudget,
      'budget_efficiency': budgetEfficiency,
      'is_saved': isSaved,
      'scheduled_at': scheduledAt?.toIso8601String(),
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'date_tips': dateTips,
    };
  }

  // Helper getters
  String get title => id != null ? 'Kế hoạch #$id' : 'Kế hoạch mới';

  String get budgetDisplay {
    if (budgetInput == null) return 'Không giới hạn';
    return _formatMoney(budgetInput!);
  }

  String get estimatedDisplay => _formatMoney(totalEstimated);

  String _formatMoney(int amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(0)}k';
    }
    return '$amount';
  }
}
