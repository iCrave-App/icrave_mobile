// lib/services/local_db.dart
import 'package:icrave_mobile/features/chat/data/message.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class LocalDatabase {
  static final LocalDatabase _instance = LocalDatabase._internal();
  static Database? _database;

  factory LocalDatabase() => _instance;

  LocalDatabase._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('icrave_app.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(
      path,
      version: 3,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE messages (
        id TEXT PRIMARY KEY,
        senderId TEXT,
        receiverId TEXT,
        text TEXT,
        type TEXT,
        status INTEGER,
        isSent INTEGER,
        channelId TEXT,
        timestamp TEXT,
        body TEXT,
        imagePath TEXT,
        filePath TEXT,
        audioPath TEXT
      )
    ''');
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 3) {
      await db.execute('DROP TABLE IF EXISTS messages');
      await _createDB(db, newVersion);
    }
  }

  // Chat Message Methods
  Future<void> insertMessage(Message message) async {
    final db = await database;
    await db.insert('messages', message.toDbJson(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> insertMessages(List<Message> messages) async {
    final db = await database;
    for (Message msg in messages) {
      await db.insert('messages', msg.toDbJson(),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  Future<List<Message>> getMessages(String channelid) async {
    final db = await database;
    final result = await db.query('messages',
        where: 'channelId = ?',
        whereArgs: [channelid],
        orderBy: 'timestamp DESC');
    return result.map((json) => Message.fromJson(json)).toList();
  }
}
