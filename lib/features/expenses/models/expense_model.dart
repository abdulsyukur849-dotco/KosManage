import '../../../core/utils/json_parser.dart';

/// Model data pengeluaran yang cocok 100% dengan JSON `api/expenses.php`.
///
/// Field GET `api/expenses.php?owner_id={owner_id}`:
/// `id`, `owner_id`, `category`, `description`, `amount`, `expense_date`, `created_at`.
class ExpenseModel {
  final int id;
  final int ownerId;
  final String category;
  final String description;
  final double amount;
  final String expenseDate;
  final String? createdAt;

  const ExpenseModel({
    required this.id,
    required this.ownerId,
    required this.category,
    required this.description,
    required this.amount,
    required this.expenseDate,
    this.createdAt,
  });

  DateTime? get expenseDateTime => JsonParser.toDateTime(expenseDate);
  DateTime? get createdAtDate => JsonParser.toDateTime(createdAt);

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      id: JsonParser.toInt(json['id']),
      ownerId: JsonParser.toInt(json['owner_id']),
      category: JsonParser.toText(json['category']).trim(),
      description: JsonParser.toText(json['description']).trim(),
      amount: JsonParser.toDouble(json['amount']),
      expenseDate: JsonParser.toText(json['expense_date']).trim(),
      createdAt: JsonParser.toNullableString(json['created_at']),
    );
  }

  /// Representasi JSON standar dari model pengeluaran (`Model -> JSON`).
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'owner_id': ownerId,
      'category': category.trim(),
      'description': description.trim(),
      'amount': amount,
      'expense_date': expenseDate.trim(),
      if (createdAt != null) 'created_at': createdAt,
    };
  }

  /// Payload JSON sesuai kontrak `POST` dan `PUT api/expenses.php`.
  Map<String, dynamic> toApiPayload({required int ownerId}) {
    return {
      'owner_id': ownerId,
      'category': category.trim(),
      'description': description.trim(),
      'amount': amount,
      'expense_date': expenseDate.trim(),
    };
  }
}
