import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart'; // Digunakan untuk tipe Database
import '../models/transaction_model.dart';
import '../database/database_helper.dart';
import '../models/report_data_model.dart';

class TransactionProvider with ChangeNotifier {
  List<TransactionModel> _transactions = [];
  List<TransactionModel> _searchedTransactions = [];

  // Instance database
  final dbHelper = DatabaseHelper.instance;

  List<TransactionModel> get transactions =>
      _searchedTransactions.isEmpty && _transactions.isNotEmpty
      ? _transactions.reversed
            .toList() // Tampilkan semua (terbaru di atas)
      : _searchedTransactions.reversed.toList(); // Tampilkan hasil pencarian

  // Hitung total income
  double get totalIncome {
    return _transactions
        .where((t) => t.type == 'income')
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  // Hitung total expense
  double get totalExpense {
    return _transactions
        .where((t) => t.type == 'expense')
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  // Hitung Current Balance
  double get currentBalance => totalIncome - totalExpense;

  // 1. READ (Load Data dari DB)
  Future<void> loadTransactions() async {
    final db = await dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseHelper.tableTransactions,
      orderBy:
          '${DatabaseHelper.columnDate} DESC', // Urutkan berdasarkan tanggal terbaru
    );

    // Data dari DB di-load ke _transactions
    _transactions = maps.map((json) => TransactionModel.fromMap(json)).toList();
    _searchedTransactions = _transactions; // Reset hasil pencarian
    notifyListeners();
  }

  // 2. CREATE / UPDATE (Add or Edit)
  Future<void> saveTransaction(TransactionModel transaction) async {
    final db = await dbHelper.database;

    if (transaction.id == null) {
      // INSERT (CREATE)
      await db.insert(
        // Tidak perlu menyimpan ID di sini, cukup panggil loadTransactions()
        DatabaseHelper.tableTransactions,
        transaction.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      // transaction.id = id; // Baris ini tidak diperlukan karena akan di-refresh di loadTransactions
    } else {
      // UPDATE
      await db.update(
        DatabaseHelper.tableTransactions,
        transaction.toMap(),
        where: '${DatabaseHelper.columnId} = ?',
        whereArgs: [transaction.id],
      );
    }

    // Muat ulang data dari database setelah operasi
    await loadTransactions();
  }

  // 3. DELETE
  Future<void> deleteTransaction(int id) async {
    final db = await dbHelper.database;
    await db.delete(
      DatabaseHelper.tableTransactions,
      where: '${DatabaseHelper.columnId} = ?',
      whereArgs: [id],
    );

    // Muat ulang data dari database setelah operasi
    await loadTransactions();
  }

  // 4. SEARCH (Logika Filter yang berjalan di memory)
  void searchTransaction(String query) {
    if (query.isEmpty) {
      _searchedTransactions = _transactions;
    } else {
      _searchedTransactions = _transactions.where((transaction) {
        final titleLower = transaction.title.toLowerCase();
        final searchLower = query.toLowerCase();
        return titleLower.contains(searchLower);
      }).toList();
    }
    notifyListeners();
  }

  List<ReportData> getExpenseReportData() {
    final Map<String, double> categoryTotals = {};

    // Ambil hanya transaksi expense
    final expenseTransactions = _transactions.where((t) => t.type == 'expense');

    // Hitung total per kategori
    for (var t in expenseTransactions) {
      categoryTotals[t.category] = (categoryTotals[t.category] ?? 0) + t.amount;
    }

    // Ubah ke List<ReportData>
    return categoryTotals.entries.map((entry) {
      return ReportData(
        category: entry.key,
        amount: entry.value,
        color: categoryColors[entry.key] ?? Colors.grey,
      );
    }).toList();
  }
}
