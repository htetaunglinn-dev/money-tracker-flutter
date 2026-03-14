class TransactionCategory {
  const TransactionCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.type,
  });

  final String id;
  final String name;
  final String icon;
  final String color;
  final String type; // 'income' | 'expense'

  factory TransactionCategory.fromJson(Map<String, dynamic> json) {
    return TransactionCategory(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: json['name'] as String,
      icon: json['icon'] as String,
      color: json['color'] as String,
      type: json['type'] as String,
    );
  }
}

class TransactionRequest {
  const TransactionRequest({
    required this.amount,
    required this.description,
    required this.type,
    required this.categoryId,
    required this.date,
  });

  final double amount;
  final String description;
  final String type; // 'income' | 'expense'
  final String categoryId;
  final DateTime date;

  Map<String, dynamic> toJson() => {
        'amount': amount,
        'description': description,
        'type': type,
        'categoryId': categoryId,
        'date': date.toIso8601String(),
      };
}
