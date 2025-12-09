import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/question_model.dart';
import 'dart:math';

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
    return await db.insert('users', {
      'username': username,
      'national_id': nationalId,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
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
      throw ("Error in get User By NationalId: $e");
    }
  }

  Future<Map<String, dynamic>?> getUserById(int id) async {
    try {
      final db = await database;
      final res = await db.query(
        'users',
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (res.isNotEmpty) return res.first;
      return null;
    } on Exception catch (e) {
      throw ("Error in get User By Id: $e");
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
  List<String> generateDateOptions() {
    final now = DateTime.now();

    String formatDate(DateTime dt) {
      final d = dt.day;
      final m = dt.month;
      final y = dt.year;
      return toArabicDigits('$d/$m/$y');
    }

    final today = formatDate(now);
    final yesterday = formatDate(now.subtract(Duration(days: 1)));
    final tomorrow = formatDate(now.add(Duration(days: 1)));
    final twoDaysAgo = formatDate(now.subtract(Duration(days: 2)));

    List<String> options = [today, yesterday, tomorrow, twoDaysAgo];
    options.shuffle(Random(42));
    return options;
  }

  String toArabicDigits(String input) {
    const english = '0123456789';
    const arabic = '٠١٢٣٤٥٦٧٨٩';

    return input.split('').map((ch) {
      final idx = english.indexOf(ch);
      if (idx >= 0) return arabic[idx];
      return ch;
    }).join();
  }

  int getCorrectDateIndex(List<String> options) {
    final now = DateTime.now();
    final todayEnglish = "${now.day}/${now.month}/${now.year}";
    final todayArabic = toArabicDigits(todayEnglish);
    return options.indexOf(todayArabic);
  }

  late final dateOptions = generateDateOptions();

  List<Question> getQuestions() {
    return [
      Question(
        id: 1,
        text: "ما هو تاريخ اليوم؟",
        options: dateOptions,
        correctIndex: getCorrectDateIndex(dateOptions),
        isImageQuestion: false,
      ),

      Question(
        id: 2,
        text: "ما الحيوان الموجود في الصورة؟",
        questionImage: "assets/images/q1.png",
        options: ["وحيد القرن", "فرس النهر", "الجاموس", "الثور"],
        correctIndex: 0,
        isImageQuestion: true,
      ),

      Question(
        id: 3,
        text: "ما أوجه التشابه بين التفاحة والبرتقالة؟",
        options: [
          "كلاهما فواكه",
          "كلاهما حيوانات",
          "كلاهما أدوات",
          "كلاهما مركبات",
        ],
        correctIndex: 0,
        isImageQuestion: false,
      ),

      Question(
        id: 4,
        text: "كم عدد أرباع الجنيه في 5.75؟",
        options: ["23", "25", "21", "28"],
        correctIndex: 0,
        isImageQuestion: false,
      ),

      Question(
        id: 5,
        text: "أنت تشتري بقالة بقيمة 3.25، كم يتبقى من 5 جنيهات؟",
        options: ["1.75", "2.25", "1.50", "1.00"],
        correctIndex: 0,
        isImageQuestion: false,
      ),

      Question(
        id: 6,
        text: "اختر الشكل المشابه للشكل التالي:",
        questionImage: "assets/images/q2.png",
        optionImages: [
          "assets/images/22.png",
          "assets/images/a2.png",
          "assets/images/23.png",
          "assets/images/24.png",
        ],
        options: ["", "", "", ""],
        correctIndex: 1,
        isImageQuestion: true,
      ),

      Question(
        id: 7,
        text: "أي ساعة مضبوطة لعشر دقائق قبل الحادية عشرة؟",
        optionImages: [
          "assets/images/33.png",
          "assets/images/34.png",
          "assets/images/a3.png",
          "assets/images/35.png",
        ],
        options: ["", "", "", ""],
        correctIndex: 2,
        isImageQuestion: true,
      ),

      Question(
        id: 8,
        text: "أي من المجموعات التالية تحتوي على أكثر من دولة واحدة؟",
        options: [
          "فرنسا – كندا – اليابان – ألمانيا",
          "إسبانيا – فرنسا – بلجيكا – هولندا",
          "اليونان – السودان – الصين – مصر",
          "جميع ما سبق",
        ],
        correctIndex: 3,
        isImageQuestion: false,
      ),

      Question(
        id: 9,
        text: "شطب ضلع واحد فقط ليبقى 5 مربعات:",
        questionImage: "assets/images/q4.png",
        optionImages: [
          "assets/images/a4.png",
          "assets/images/44.png",
          "assets/images/45.png",
          "assets/images/46.png",
        ],
        options: ["", "", "", ""],
        correctIndex: 0,
        isImageQuestion: true,
      ),

      Question(
        id: 10,
        text: "شطب خطين ليبقى 3 مثلثات:",
        optionImages: [
          "assets/images/55.png",
          "assets/images/56.png",
          "assets/images/57.png",
          "assets/images/a5.png",
        ],
        options: ["", "", "", ""],
        correctIndex: 3,
        isImageQuestion: true,
      ),

      Question(
        id: 11,
        text: "وصل خطًا من دائرة إلى أخرى من 1 إلى 6:",
        questionImage: "assets/images/q6.png",
        optionImages: [
          "assets/images/66.png",
          "assets/images/67.png",
          "assets/images/68.png",
          "assets/images/a6.jpg",
        ],
        options: ["", "", "", ""],
        correctIndex: 3,
        isImageQuestion: true,
      ),

      Question(
        id: 12,
        text: "اختر الإجابة المتفق عليها:",
        options: ["أحسنت", "انتهت الأسئلة", "لقد انتهيت", "بالتوفيق"],
        correctIndex: 2,
        isImageQuestion: false,
      ),
    ];
  }
}
