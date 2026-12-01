
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('animora.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 3,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE pets (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            type TEXT NOT NULL,
            breed TEXT NOT NULL,
            age TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE schedules (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            pet_id INTEGER NOT NULL,
            title TEXT NOT NULL,
            date_time TEXT NOT NULL,
            FOREIGN KEY (pet_id)
              REFERENCES pets (id)
              ON DELETE CASCADE
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE schedules (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              pet_id INTEGER NOT NULL,
              title TEXT NOT NULL,
              date_time TEXT NOT NULL,
              FOREIGN KEY (pet_id)
                REFERENCES pets (id)
                ON DELETE CASCADE
            )
          ''');
        }

        if (oldVersion >= 2 && oldVersion < 3) {
          await db.execute('''
            CREATE TABLE schedules_new (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              pet_id INTEGER NOT NULL,
              title TEXT NOT NULL,
              date_time TEXT NOT NULL,
              FOREIGN KEY (pet_id)
                REFERENCES pets (id)
                ON DELETE CASCADE
            )
          ''');

          await db.execute('''
            INSERT INTO schedules_new
              (id, pet_id, title, date_time)
            SELECT schedules.id, schedules.pet_id,
                   schedules.title, schedules.date_time
            FROM schedules
            INNER JOIN pets ON schedules.pet_id = pets.id
          ''');

          await db.execute('DROP TABLE schedules');

          await db.execute(
            'ALTER TABLE schedules_new RENAME TO schedules'
          );
        }
      },
    );
  }

  // PET FUNCTIONS

  Future<int> insertPet(Map<String, dynamic> pet) async {
    final db = await database;
    return await db.insert('pets', pet);
  }

  Future<List<Map<String, dynamic>>> getPets() async {
    final db = await database;
    return await db.query('pets', orderBy: 'id DESC');
  }

  Future<int> updatePet(
    int id,
    Map<String, dynamic> pet,
  ) async {
    final db = await database;
    return await db.update(
      'pets',
      pet,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deletePet(int id) async {
    final db = await database;
    return await db.delete(
      'pets',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // SCHEDULE FUNCTIONS

  Future<int> insertSchedule(
    Map<String, dynamic> schedule,
  ) async {
    final db = await database;
    return await db.insert('schedules', schedule);
  }

  Future<List<Map<String, dynamic>>> getSchedules() async {
    final db = await database;

    return await db.rawQuery('''
      SELECT
        schedules.*,
        pets.name AS pet_name
      FROM schedules
      INNER JOIN pets ON schedules.pet_id = pets.id
      ORDER BY schedules.date_time ASC
    ''');
  }

  Future<int> updateSchedule(
    int id,
    Map<String, dynamic> schedule,
  ) async {
    final db = await database;
    return await db.update(
      'schedules',
      schedule,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteSchedule(int id) async {
    final db = await database;
    return await db.delete(
      'schedules',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
