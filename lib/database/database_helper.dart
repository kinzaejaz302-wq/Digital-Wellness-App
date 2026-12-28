
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('digital_wellness.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 3,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE goals (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        goal TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE settings (
        settingKey TEXT PRIMARY KEY,
        settingValue TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE focus_sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sessionDate TEXT NOT NULL,
        durationSeconds INTEGER NOT NULL
      )
    ''');
  }

  Future<void> _onUpgrade(
      Database db,
      int oldVersion,
      int newVersion,
      ) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE settings (
          settingKey TEXT PRIMARY KEY,
          settingValue TEXT NOT NULL
        )
      ''');
    }

    if (oldVersion < 3) {
      await db.execute('''
        CREATE TABLE focus_sessions (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          sessionDate TEXT NOT NULL,
          durationSeconds INTEGER NOT NULL
        )
      ''');
    }
  }

  // SAVE GOALS
  Future<void> saveGoals(List<String> goals) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.delete('goals');

      for (String goal in goals) {
        await txn.insert('goals', {'goal': goal});
      }
    });
  }

  // GET GOALS
  Future<List<String>> getGoals() async {
    final db = await database;
    final result = await db.query('goals');

    return result.map((row) => row['goal'] as String).toList();
  }

  // DELETE GOALS
  Future<void> deleteGoals() async {
    final db = await database;
    await db.delete('goals');
  }

  // SAVE PROFILE
  Future<void> saveProfile(String name, String email) async {
    final db = await database;

    await db.insert(
      'settings',
      {'settingKey': 'userName', 'settingValue': name},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    await db.insert(
      'settings',
      {'settingKey': 'userEmail', 'settingValue': email},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // GET PROFILE
  Future<Map<String, String>> getProfile() async {
    final db = await database;
    final result = await db.query('settings');

    final Map<String, String> profile = {};

    for (var row in result) {
      final key = row['settingKey'] as String;
      final value = row['settingValue'] as String;

      if (key == 'userName' || key == 'userEmail') {
        profile[key] = value;
      }
    }

    return profile;
  }

  // SAVE SLEEP SETTINGS
  Future<void> saveSleepSettings({
    required String bedtime,
    required String wakeupTime,
    required bool sleepReminder,
  }) async {
    final db = await database;

    final settings = {
      'sleepBedtime': bedtime,
      'sleepWakeupTime': wakeupTime,
      'sleepReminder': sleepReminder.toString(),
    };

    for (var entry in settings.entries) {
      await db.insert(
        'settings',
        {
          'settingKey': entry.key,
          'settingValue': entry.value,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  // GET SLEEP SETTINGS
  Future<Map<String, String>> getSleepSettings() async {
    final db = await database;
    final result = await db.query('settings');

    final Map<String, String> settings = {};

    for (var row in result) {
      final key = row['settingKey'] as String;

      if (key == 'sleepBedtime' ||
          key == 'sleepWakeupTime' ||
          key == 'sleepReminder') {
        settings[key] = row['settingValue'] as String;
      }
    }

    return settings;
  }

  // SAVE FOCUS SETTINGS
  Future<void> saveFocusSettings({
    required int duration,
    required String task,
  }) async {
    final db = await database;

    await db.insert(
      'settings',
      {'settingKey': 'focusDuration', 'settingValue': duration.toString()},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    await db.insert(
      'settings',
      {'settingKey': 'focusTask', 'settingValue': task},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // GET FOCUS SETTINGS
  Future<Map<String, String>> getFocusSettings() async {
    final db = await database;
    final result = await db.query('settings');

    final Map<String, String> settings = {};

    for (var row in result) {
      final key = row['settingKey'] as String;

      if (key == 'focusDuration' || key == 'focusTask') {
        settings[key] = row['settingValue'] as String;
      }
    }

    return settings;
  }

  // SAVE CONTENT BLOCKER SETTINGS
  Future<void> saveContentBlockerSettings({
    required bool blockerEnabled,
    required bool socialMedia,
    required bool games,
    required bool entertainment,
    required bool shopping,
  }) async {
    final db = await database;

    final settings = {
      'blockerEnabled': blockerEnabled,
      'socialMedia': socialMedia,
      'games': games,
      'entertainment': entertainment,
      'shopping': shopping,
    };

    for (var entry in settings.entries) {
      await db.insert(
        'settings',
        {
          'settingKey': entry.key,
          'settingValue': entry.value.toString(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  // GET CONTENT BLOCKER SETTINGS
  Future<Map<String, String>> getContentBlockerSettings() async {
    final db = await database;
    final result = await db.query('settings');

    final Map<String, String> settings = {};

    const keys = [
      'blockerEnabled',
      'socialMedia',
      'games',
      'entertainment',
      'shopping',
    ];

    for (var row in result) {
      final key = row['settingKey'] as String;

      if (keys.contains(key)) {
        settings[key] = row['settingValue'] as String;
      }
    }

    return settings;
  }

  // SAVE COMPLETED FOCUS SESSION
  Future<void> saveFocusSession(int durationSeconds) async {
    if (durationSeconds <= 0) return;

    final db = await database;
    final date = _dateKey(DateTime.now());

    await db.insert('focus_sessions', {
      'sessionDate': date,
      'durationSeconds': durationSeconds,
    });
  }

  // DATE FORMAT
  String _dateKey(DateTime date) {
    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  // GET DAILY FOCUS TIME FOR LAST 7 DAYS
  Future<Map<String, int>> getDailyFocusSecondsForLastSevenDays() async {
    final db = await database;

    final today = DateTime.now();
    final firstDay = DateTime(today.year, today.month, today.day)
        .subtract(const Duration(days: 6));

    final firstDate = _dateKey(firstDay);

    final result = await db.rawQuery(
      '''
      SELECT sessionDate, SUM(durationSeconds) AS totalSeconds
      FROM focus_sessions
      WHERE sessionDate >= ?
      GROUP BY sessionDate
      ''',
      [firstDate],
    );

    final Map<String, int> dailyTotals = {};

    for (var row in result) {
      dailyTotals[row['sessionDate'] as String] =
          (row['totalSeconds'] as num).toInt();
    }

    return dailyTotals;
  }

  // GET TODAY'S COMPLETED FOCUS TIME
  Future<int> getTodayFocusSeconds() async {
    final db = await database;
    final today = _dateKey(DateTime.now());

    final result = await db.rawQuery(
      '''
      SELECT SUM(durationSeconds) AS totalSeconds
      FROM focus_sessions
      WHERE sessionDate = ?
      ''',
      [today],
    );

    return (result.first['totalSeconds'] as num?)?.toInt() ?? 0;
  }

  // GET TOTAL COMPLETED FOCUS SESSIONS
  Future<int> getTotalFocusSessions() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM focus_sessions',
    );

    return (result.first['total'] as num?)?.toInt() ?? 0;
  }

  // GET TOTAL FOCUS TIME
  Future<int> getTotalFocusSeconds() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT SUM(durationSeconds) AS totalSeconds FROM focus_sessions',
    );

    return (result.first['totalSeconds'] as num?)?.toInt() ?? 0;
  }

  // GET TODAY'S COMPLETED SESSION COUNT
  Future<int> getTodayFocusSessionCount() async {
    final db = await database;
    final today = _dateKey(DateTime.now());

    final result = await db.rawQuery(
      '''
      SELECT COUNT(*) AS total
      FROM focus_sessions
      WHERE sessionDate = ?
      ''',
      [today],
    );

    return (result.first['total'] as num?)?.toInt() ?? 0;
  }

  // GET CURRENT CONSECUTIVE DAY STREAK
  Future<int> getCurrentFocusStreak() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT DISTINCT sessionDate FROM focus_sessions',
    );

    final dates = result
        .map((row) => row['sessionDate'] as String)
        .toSet();

    final now = DateTime.now();
    DateTime checkDate = DateTime(now.year, now.month, now.day);

    // If there is no session today, check from yesterday.
    if (!dates.contains(_dateKey(checkDate))) {
      checkDate = checkDate.subtract(const Duration(days: 1));
    }

    int streak = 0;

    while (dates.contains(_dateKey(checkDate))) {
      streak++;
      checkDate = checkDate.subtract(const Duration(days: 1));
    }

    return streak;
  }

  // GET LONGEST FOCUS STREAK
  Future<int> getLongestFocusStreak() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT DISTINCT sessionDate FROM focus_sessions ORDER BY sessionDate',
    );

    if (result.isEmpty) return 0;

    int longest = 1;
    int current = 1;

    DateTime previous =
    DateTime.parse(result.first['sessionDate'] as String);

    for (int i = 1; i < result.length; i++) {
      final currentDate =
      DateTime.parse(result[i]['sessionDate'] as String);

      if (currentDate.difference(previous).inDays == 1) {
        current++;
      } else {
        current = 1;
      }

      if (current > longest) {
        longest = current;
      }

      previous = currentDate;
    }

    return longest;
  }

  // CHECK WHETHER SLEEP ROUTINE IS SET
  Future<bool> isSleepRoutineSet() async {
    final settings = await getSleepSettings();

    return (settings['sleepBedtime']?.isNotEmpty ?? false) &&
        (settings['sleepWakeupTime']?.isNotEmpty ?? false);
  }
}
