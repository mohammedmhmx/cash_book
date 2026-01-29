import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DBHelper {
  DBHelper._();
  static final DBHelper i = DBHelper._();

  Database? _db;

  Future<Database> get db async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final p = join(await getDatabasesPath(), 'cash_book.db');
    return openDatabase(
      p,
      version: 1,
      onCreate: (d, v) async {
        await d.execute('''
          CREATE TABLE transactions(
            id TEXT PRIMARY KEY,
            description TEXT NOT NULL,
            amount REAL NOT NULL,
            type TEXT NOT NULL,
            date INTEGER NOT NULL,
            category TEXT NOT NULL,
            notes TEXT
          )
        ''');
        await d.execute('''
          CREATE TABLE notes(
            id TEXT PRIMARY KEY,
            content TEXT NOT NULL,
            date INTEGER NOT NULL
          )
        ''');
      },
    );
  }
}