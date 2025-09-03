import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('heroes.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE heroes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        strength INTEGER,
        speed INTEGER,
        height REAL,
        weight REAL,
        universe TEXT,
        enemy TEXT,
        weakness TEXT,
        description TEXT,
        imagePath TEXT,
        isFavorite INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE hero_images (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        heroId INTEGER,
        imagePath TEXT,
        FOREIGN KEY(heroId) REFERENCES heroes(id) ON DELETE CASCADE
      )
    ''');
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS hero_images (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          heroId INTEGER,
          imagePath TEXT,
          FOREIGN KEY(heroId) REFERENCES heroes(id) ON DELETE CASCADE
        )
      ''');
    }
  }

  Future<int> insertHero(Map<String, dynamic> hero) async {
    final db = await instance.database;
    return await db.insert('heroes', hero);
  }

  Future<List<Map<String, dynamic>>> getHeroes() async {
    final db = await instance.database;
    return await db.query(
      'heroes',
      columns: ['id', 'name', 'universe', 'imagePath', 'isFavorite'],
      orderBy: 'name ASC',
    );
  }

  Future<int> updateHero(Map<String, dynamic> hero) async {
    final db = await instance.database;
    return await db.update(
      'heroes',
      hero,
      where: 'id = ?',
      whereArgs: [hero['id']],
    );
  }

  Future<int> deleteHero(int id) async {
    final db = await instance.database;
    await db.delete('hero_images', where: 'heroId = ?', whereArgs: [id]);
    return await db.delete('heroes', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> insertHeroImage(int heroId, String path) async {
    final db = await instance.database;
    return await db.insert('hero_images', {
      'heroId': heroId,
      'imagePath': path,
    });
  }

  Future<List<Map<String, dynamic>>> getHeroImages(int heroId) async {
    final db = await instance.database;
    return await db.query(
      'hero_images',
      where: 'heroId = ?',
      whereArgs: [heroId],
    );
  }

  Future<int> deleteHeroImage(int id) async {
    final db = await instance.database;
    return await db.delete('hero_images', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> getFavoriteHeroes() async {
    final db = await instance.database;
    return await db.query(
      'heroes',
      columns: ['id', 'name', 'universe', 'imagePath', 'isFavorite'],
      where: 'isFavorite = ?',
      whereArgs: [1],
      orderBy: 'name ASC',
    );
  }

  Future<List<Map<String, dynamic>>> searchHeroes(String query) async {
    final db = await instance.database;
    return await db.query(
      'heroes',
      columns: ['id', 'name', 'universe', 'imagePath', 'isFavorite'],
      where: 'name LIKE ?',
      whereArgs: ['%$query%'],
      orderBy: 'name ASC',
    );
  }

  Future<List<Map<String, dynamic>>> getHeroesByUniverse(String universe) async {
    final db = await instance.database;
    if (universe == 'all') {
      return getHeroes();
    }
    return await db.query(
      'heroes',
      columns: ['id', 'name', 'universe', 'imagePath', 'isFavorite'],
      where: 'universe = ?',
      whereArgs: [universe],
      orderBy: 'name ASC',
    );
  }
}
