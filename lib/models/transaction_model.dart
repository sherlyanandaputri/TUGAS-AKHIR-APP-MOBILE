class TransactionModel {
  final int? id;
  final String title;
  final double amount;
  final String type; // 'income' atau 'expense'
  final String category;
  final String date;

  TransactionModel({
    this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
  });

  TransactionModel copyWith({
    int? id,
    String? title,
    double? amount,
    String? type,
    String? category,
    String? date,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      date: date ?? this.date,
    );
  }

  // Convert ke Map untuk disimpan ke SQLite
  Map<String, dynamic> toMap() {
    return {
      // Pastikan 'id' hanya dikirim jika ada (untuk operasi UPDATE)
      'id': id, 
      'title': title,
      'amount': amount,
      'type': type,
      'category': category,
      'date': date,
    };
  }

  // Convert dari Map (SQLite) ke Object Dart
  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] as int?,
      title: map['title'] as String,
      // Penting: SQLite menyimpan angka sebagai REAL, yang kadang dikembalikan sebagai int/double. 
      // Menggunakan .toDouble() memastikan tipe datanya benar.
      amount: (map['amount'] as num).toDouble(), 
      type: map['type'] as String,
      category: map['category'] as String,
      date: map['date'] as String,
    );
  }
}