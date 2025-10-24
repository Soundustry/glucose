import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:intl/intl.dart';

import '../model/blood_glucose_item.dart';

class BloodGlucoseDbHelper {
  static final BloodGlucoseDbHelper _instance = BloodGlucoseDbHelper._internal();
  factory BloodGlucoseDbHelper() => _instance;
  BloodGlucoseDbHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'glucose.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE blood_glucose_table (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        session INTEGER NOT NULL,
        date TEXT NOT NULL,
        time TEXT NOT NULL,
        glucose REAL NOT NULL
      )
    ''');
  }

  Future<void> deleteAllRecords() async {
    final db = await database;
    await db.delete('blood_glucose_table');
  }

  Future<void> deleteChecks(List<BloodGlucoseItem> items) async {
    final db = await database;
    final ids = items.map((item) => item.id).whereType<int>().toList();
    if (ids.isEmpty) return;

    final idString = ids.map((id) => id.toString()).join(',');
    await db.delete(
      'blood_glucose_table',
      where: 'id IN ($idString)',
    );
  }


  /// 최근 5개의 데이터를 가져오는 함수
  Future<List<BloodGlucoseItem>> getRecentRecords() async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query(
      'blood_glucose_table',
      orderBy: 'id DESC',
      limit: 5,
    );

    // 가져온 데이터를 BloodGlucoseItem 리스트로 변환
    List<BloodGlucoseItem> items = result.reversed.map((map) => BloodGlucoseItem.fromMap(map)).toList();

    // 부족한 개수를 채우기 위해 빈 데이터 추가
    while (items.length < 5) {
      items.add(BloodGlucoseItem(
        id: -1, // 기본값 또는 특정 값 사용
        glucose: 0, // 기본 혈당값
        session: 0, // 기본 세션 값
        date: 'N/A', // 기본 시간 값
        time: 'N/A',
      ));
    }

    return items;
  }

  /// 전체 데이터를 가져오는 함수
  Future<List<BloodGlucoseItem>> getAllRecords() async {
    final db = await database;

    // 모든 데이터를 가져옴
    final List<Map<String, dynamic>> result = await db.query(
      'blood_glucose_table',
      orderBy: 'id ASC', // ID 기준 오름차순으로 정렬
      // limit: 100
    );

    // Map 리스트를 BloodGlucoseItem 리스트로 변환
    return result.map((map) => BloodGlucoseItem.fromMap(map)).toList();
  }

  Future<BloodGlucoseItem?> getLastRecords() async {
    final db = await database;

    final List<Map<String, dynamic>> recentData = await db.query(
      'blood_glucose_table',
      orderBy: 'id DESC',
      limit: 1,
    );

    if (recentData.isNotEmpty) {
      final latestRecord = BloodGlucoseItem.fromMap(recentData.first);
      return latestRecord;
    } else {
      return null;
    }
  }

  /// 새로운 혈당 데이터를 삽입하는 함수
  Future<int> insertRecord(double glucose) async {
    final db = await database;

    int newSession = 1;
    final now = DateTime.now();
    final today = DateFormat('yyyy-MM-dd').format(now);
    final time = DateFormat('HH:mm').format(now);

    final List<Map<String, dynamic>> recentData = await db.query(
      'blood_glucose_table',
      orderBy: 'id DESC',
      limit: 1,
    );

    if (recentData.isNotEmpty) {
      final latestRecord = BloodGlucoseItem.fromMap(recentData.first);

      if (latestRecord.date == today) {
        newSession = latestRecord.session + 1;
        print('$latestRecord.session');
        print('$newSession');
      }
    }

    final record = BloodGlucoseItem(
      session: newSession,
      date: today,
      time: time,
      glucose: glucose,
    );


    return await db.insert(
      'blood_glucose_table',
      record.toMap(),
    );
  }
}
