import 'category.dart';

class TransactionModel {
  final int? id;
  final double amount;
  final int categoryId;
  final DateTime date;
  final String note;
  final bool isIncome;
  
  // Joined field
  final Category? category;

  TransactionModel({
    this.id,
    required this.amount,
    required this.categoryId,
    required this.date,
    required this.note,
    required this.isIncome,
    this.category,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'category_id': categoryId,
      'date': date.toIso8601String(),
      'note': note,
      'is_income': isIncome ? 1 : 0,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map, {Category? category}) {
    return TransactionModel(
      id: map['id'] as int?,
      amount: map['amount'] as double,
      categoryId: map['category_id'] as int,
      date: DateTime.parse(map['date'] as String),
      note: map['note'] as String,
      isIncome: (map['is_income'] as int) == 1,
      category: category,
    );
  }
}
