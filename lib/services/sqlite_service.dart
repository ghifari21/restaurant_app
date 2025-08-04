import 'package:restaurant_app/data/models/restaurant_entity.dart';
import 'package:sqflite/sqflite.dart';

class SqliteService {
  static const _databaseName = 'restaurantlist.db';
  static const _tableName = 'restaurant';
  static const _version = 1;

  Future<void> createTables(Database db) async {
    await db.execute("""CREATE TABLE $_tableName(
       id TEXT PRIMARY KEY NOT NULL,
       name TEXT NOT NULL,
       description TEXT NOT NULL,
       pictureId TEXT NOT NULL,
       city TEXT NOT NULL,
       rating REAL NOT NULL
     )
     """);
  }

  Future<Database> _initDb() async {
    return openDatabase(
      _databaseName,
      version: _version,
      onCreate: (Database db, _) async {
        await createTables(db);
      },
    );
  }

  Future<int> insertItem(RestaurantEntity restaurant) async {
    final db = await _initDb();

    final data = restaurant.toJson();
    final id = await db.insert(
      _tableName,
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    return id;
  }

  Future<List<RestaurantEntity>> getAllItems() async {
    final db = await _initDb();
    final results = await db.query(_tableName, orderBy: 'id');

    return results.map((result) => RestaurantEntity.fromJson(result)).toList();
  }

  Future<int> removeItem(String id) async {
    final db = await _initDb();
    final result = await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );

    return result;
  }
}
