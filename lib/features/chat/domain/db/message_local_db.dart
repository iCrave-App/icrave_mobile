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
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE messages (
        id TEXT,
        senderId TEXT,
        receiverId TEXT,
        text TEXT,
        type TEXT,
        status TEXT,
        isSent INTEGER,
        channelId TEXT,
        timestamp TEXT
      )
    ''');
  }

  // Chat Message Methods
  Future<void> insertMessage(Message message) async {
    final db = await database;
    await db.insert('messages', message.toJson());
  }

  Future<void> insertMessages(List<Message> messages) async {
    final db = await database;
    for (Message msg in messages) {
      await db.insert('messages', msg.toJson());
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
