import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/contact.dart';
import '../models/incident.dart';

class StorageService {
  static Database? _db;

  static Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  static Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    return openDatabase(
      join(dbPath, 'Trinetra.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE contacts (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            phone TEXT NOT NULL,
            priority INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE incidents (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            triggered_at TEXT NOT NULL,
            latitude TEXT NOT NULL,
            longitude TEXT NOT NULL,
            location_address TEXT NOT NULL,
            was_cancelled INTEGER DEFAULT 0
          )
        ''');
      },
    );
  }

  // ── CONTACTS ──
  static Future<List<Contact>> getContacts() async {
    final db = await database;
    final maps = await db.query('contacts', orderBy: 'priority ASC');
    return maps.map((m) => Contact.fromMap(m)).toList();
  }

  static Future<void> saveContact(Contact contact) async {
    final db = await database;
    if (contact.id == null) {
      await db.insert('contacts', contact.toMap());
    } else {
      await db.update('contacts', contact.toMap(),
          where: 'id = ?', whereArgs: [contact.id]);
    }
  }

  static Future<void> deleteContact(int id) async {
    final db = await database;
    await db.delete('contacts', where: 'id = ?', whereArgs: [id]);
  }

  // ── INCIDENTS ──
  static Future<List<Incident>> getIncidents() async {
    final db = await database;
    final maps = await db.query('incidents', orderBy: 'triggered_at DESC');
    return maps.map((m) => Incident.fromMap(m)).toList();
  }

  static Future<void> saveIncident(Incident incident) async {
    final db = await database;
    await db.insert('incidents', incident.toMap());
  }
}
