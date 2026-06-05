import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/contact_model.dart';
import 'contact_repository.dart';

class SqliteContactRepository implements ContactRepository {
  static Database? _database;
  final _contactsController = StreamController<List<ContactModel>>.broadcast();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'contacts.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE contacts (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            phone TEXT,
            email TEXT,
            address TEXT,
            isFavorite INTEGER NOT NULL DEFAULT 0,
            createdAt TEXT NOT NULL
          )
        ''');
      },
    );
  }

  // Trigger stream update
  Future<void> _notifyContacts() async {
    try {
      final list = await getContacts();
      _contactsController.add(list);
    } catch (e) {
      _contactsController.addError(e);
    }
  }

  @override
  Stream<List<ContactModel>> watchContacts() {
    _notifyContacts();
    return _contactsController.stream;
  }

  @override
  Future<List<ContactModel>> getContacts() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'contacts',
      orderBy: 'name COLLATE NOCASE ASC',
    );
    return List.generate(maps.length, (i) => ContactModel.fromMap(maps[i]));
  }

  @override
  Future<void> saveContact(ContactModel contact) async {
    final db = await database;
    await db.insert(
      'contacts',
      contact.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await _notifyContacts();
  }

  @override
  Future<void> deleteContact(String id) async {
    final db = await database;
    await db.delete(
      'contacts',
      where: 'id = ?',
      whereArgs: [id],
    );
    await _notifyContacts();
  }

  @override
  Future<void> toggleFavorite(String id, bool isFavorite) async {
    final db = await database;
    await db.update(
      'contacts',
      {'isFavorite': isFavorite ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
    await _notifyContacts();
  }
}
