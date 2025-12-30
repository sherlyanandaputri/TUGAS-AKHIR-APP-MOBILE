import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  // Nama Tabel dan Kolom (Konsisten dengan TransactionModel)
  static const String tableTransactions = 'transactions';
  static const String columnId = 'id';
  static const String columnTitle = 'title';
  static const String columnAmount = 'amount';
  static const String columnType = 'type'; // income atau expense
  static const String columnCategory = 'category';
  static const String columnDate = 'date'; // disimpan sebagai String ISO8601

  // 1. Getter Database
  Future<Database> get database async {
    if (_database != null) return _database!;
    
    _database = await _initDB('moneytrack.db');
    return _database!;
  }

  // 2. Inisialisasi Database
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,

      onCreate: _createDB, 
    );
  }

  // 3. Fungsi Membuat Tabel
  Future<void> _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    // Gunakan REAL untuk angka desimal/double di SQLite
    const doubleType = 'REAL NOT NULL'; 

    await db.execute('''
      CREATE TABLE $tableTransactions ( 
        $columnId $idType, 
        $columnTitle $textType,
        $columnAmount $doubleType,
        $columnType $textType,
        $columnCategory $textType,
        $columnDate $textType
      )
    ''');
  }
  
}