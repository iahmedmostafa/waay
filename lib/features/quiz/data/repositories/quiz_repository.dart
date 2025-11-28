import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/question_model.dart';

class QuizRepository {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('waay.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    // users table
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT,
        national_id TEXT UNIQUE
      )
    ''');

    // results table linked to users
    await db.execute('''
      CREATE TABLE results (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        score INTEGER,
        totalQuestions INTEGER,
        date TEXT,
        status TEXT,
        answers TEXT,
        user_id INTEGER,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');
    print("Database and tables created############");
  }

  // ---------------- Users CRUD ---------------- //

  Future<int> addUser(String username, String nationalId) async {
    final db = await database;
    return await db.insert(
      'users',
      {'username': username, 'national_id': nationalId},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<Map<String, dynamic>?> getUserByNationalId(String nationalId) async {
    try {
      final db = await database;

      final res = await db.query(
        'users',
        where: 'national_id = ?',
        whereArgs: [nationalId],
        limit: 1,
      );

      if (res.isNotEmpty) {
        return res.first; // Map<String, dynamic>
      }

      return null; // User not found
    } catch (e) {
      throw("Error in get User By NationalId: $e");
    }
  }


  Future<Map<String, dynamic>?> getUserById(int id) async {
    try {
      final db = await database;
      final res = await db.query('users', where: 'id = ?', whereArgs: [id], limit: 1);
      if (res.isNotEmpty) return res.first;
      return null;
    } on Exception catch (e) {
      throw("Error in get User By Id: $e");

    }
  }

  // ---------------- Results CRUD ----------------

  // saveResult now takes a userId to link the result
  Future<int> saveResult(QuizResult result) async {
    final db = await database;
    return await db.insert('results', result.toMap());
  }

  // If you want to explicitly pass userId and a QuizResult-like map:
  Future<int> saveResultForUser(QuizResult result, int userId) async {
    final db = await database;
    final data = result.toMap()..['user_id'] = userId;
    return await db.insert('results', data);
  }

  Future<List<QuizResult>> getHistory() async {
    final db = await database;
    final maps = await db.query('results', orderBy: 'id DESC');

    return maps.map((m) => QuizResult.fromMap(m)).toList();
  }

  // Get history filtered by user id
  Future<List<QuizResult>> getHistoryByUser(int userId) async {
    final db = await database;
    final maps = await db.query(
      'results',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
    );
    return maps.map((m) => QuizResult.fromMap(m)).toList();
  }

  // delete all data (optional - useful during dev)
  Future<void> deleteAllData() async {
    final db = await database;
    await db.delete('results');
    await db.delete('users');
  }

  // Future<void> close() async {
  //   final db = await database;
  //   db.close();
  // }

  List<Question> getQuestions() {
    return [
      Question(
        id: 1,
        text: 'ما هو يوم الأسبوع اليوم؟',
        options: ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس'],
        correctIndex:
            1, // Assuming Tuesday for demo, logic should handle "Today" dynamically if real, but static for now
      ),
      Question(
        id: 2,
        text: 'ما هو الشهر الحالي؟',
        options: ['سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'],
        correctIndex: 1,
      ),
      Question(
        id: 3,
        text: 'ما هي عاصمة مصر؟',
        options: ['الإسكندرية', 'القاهرة', 'الجيزة', 'أسوان'],
        correctIndex: 1,
      ),
      Question(
        id: 4,
        text: 'كم عدد أيام السنة؟',
        options: ['360', '365', '366', '350'],
        correctIndex: 1,
      ),
      Question(
        id: 5,
        text: 'من هو أول الخلفاء الراشدين؟',
        options: [
          'عمر بن الخطاب',
          'علي بن أبي طالب',
          'أبو بكر الصديق',
          'عثمان بن عفان',
        ],
        correctIndex: 2,
      ),
    ];
  }
}
