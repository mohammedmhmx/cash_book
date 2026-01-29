enum TxType { received, paid }

class TransactionModel {
  final String id;
  final String description;
  final double amount;
  final TxType type;
  final DateTime date;
  final String category;
  final String? notes;

  TransactionModel({
    required this.id,
    required this.description,
    required this.amount,
    required this.type,
    required this.date,
    required this.category,
    this.notes,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'description': description,
        'amount': amount,
        'type': type.name,
        'date': date.millisecondsSinceEpoch,
        'category': category,
        'notes': notes,
      };

  static TransactionModel fromMap(Map<String, Object?> m) => TransactionModel(
        id: m['id'] as String,
        description: m['description'] as String,
        amount: (m['amount'] as num).toDouble(),
        type: (m['type'] as String) == 'received' ? TxType.received : TxType.paid,
        date: DateTime.fromMillisecondsSinceEpoch(m['date'] as int),
        category: (m['category'] as String?) ?? 'General',
        notes: m['notes'] as String?,
      );
}