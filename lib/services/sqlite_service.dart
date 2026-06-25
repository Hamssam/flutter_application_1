import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/character_model.dart';
import '../models/task_model.dart' as task_model;

class SqliteService {
  static final SqliteService _instance = SqliteService._internal();
  static Database? _database;

  SqliteService._internal();

  factory SqliteService() => _instance;

  static Future<void> initialize() async {
    await _instance._initDB();
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'lifequest.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE characters (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            characterClass TEXT NOT NULL,
            level INTEGER NOT NULL,
            currentXp INTEGER NOT NULL,
            maxXp INTEGER NOT NULL,
            hp INTEGER NOT NULL,
            maxHp INTEGER NOT NULL,
            gold INTEGER NOT NULL,
            avatarAsset TEXT NOT NULL,
            createdAt TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE tasks (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            description TEXT NOT NULL,
            difficulty TEXT NOT NULL,
            iconAsset TEXT NOT NULL,
            location TEXT NOT NULL,
            duration TEXT NOT NULL,
            xpReward INTEGER NOT NULL,
            isCompleted INTEGER NOT NULL DEFAULT 0,
            createdAt TEXT NOT NULL
          )
        ''');
      },
    );
  }

  // ==================== CHARACTER DATA ====================

  Future<void> saveCharacter(Character character) async {
    final db = await database;
    await db.insert(
      'characters',
      {
        'id': character.id,
        'name': character.name,
        'characterClass': character.characterClass,
        'level': character.level,
        'currentXp': character.currentXp,
        'maxXp': character.maxXp,
        'hp': character.hp,
        'maxHp': character.maxHp,
        'gold': character.gold,
        'avatarAsset': character.avatarAsset,
        'createdAt': character.createdAt.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Character?> loadCharacter() async {
    final db = await database;
    final maps = await db.query('characters', limit: 1);
    if (maps.isEmpty) return null;
    final map = maps.first;
    return Character(
      id: map['id'] as String,
      name: map['name'] as String,
      characterClass: map['characterClass'] as String,
      level: map['level'] as int,
      currentXp: map['currentXp'] as int,
      maxXp: map['maxXp'] as int,
      hp: map['hp'] as int,
      maxHp: map['maxHp'] as int,
      gold: map['gold'] as int,
      avatarAsset: map['avatarAsset'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  Future<void> updateCharacterXp(String characterId, int xp) async {
    final db = await database;
    final maps = await db.query('characters', where: 'id = ?', whereArgs: [characterId]);
    if (maps.isEmpty) return;
    final current = maps.first['currentXp'] as int;
    await db.update(
      'characters',
      {'currentXp': current + xp},
      where: 'id = ?',
      whereArgs: [characterId],
    );
  }

  Future<void> updateCharacterGold(String characterId, int gold) async {
    final db = await database;
    final maps = await db.query('characters', where: 'id = ?', whereArgs: [characterId]);
    if (maps.isEmpty) return;
    final current = maps.first['gold'] as int;
    await db.update(
      'characters',
      {'gold': current + gold},
      where: 'id = ?',
      whereArgs: [characterId],
    );
  }

  // ==================== TASK DATA ====================

  Future<void> saveTask(task_model.Task task) async {
    final db = await database;
    await db.insert(
      'tasks',
      {
        'id': task.id,
        'title': task.title,
        'description': task.description,
        'difficulty': task.difficulty.name,
        'iconAsset': task.iconAsset,
        'location': task.location,
        'duration': task.duration,
        'xpReward': task.xpReward,
        'isCompleted': task.isCompleted ? 1 : 0,
        'createdAt': task.createdAt.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<task_model.Task>> loadTasks() async {
    final db = await database;
    final maps = await db.query('tasks');
    return maps.map((map) => task_model.Task(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String,
      difficulty: _parseDifficulty(map['difficulty'] as String),
      iconAsset: map['iconAsset'] as String,
      location: map['location'] as String,
      duration: map['duration'] as String,
      isCompleted: (map['isCompleted'] as int) == 1,
      createdAt: DateTime.parse(map['createdAt'] as String),
    )).toList();
  }

  Future<void> completeTask(String taskId) async {
    final db = await database;
    await db.update(
      'tasks',
      {'isCompleted': 1},
      where: 'id = ?',
      whereArgs: [taskId],
    );
  }

  // ==================== HELPER METHODS ====================

  task_model.TaskDifficulty _parseDifficulty(String difficulty) {
    switch (difficulty) {
      case 'medium': return task_model.TaskDifficulty.medium;
      case 'hard': return task_model.TaskDifficulty.hard;
      default: return task_model.TaskDifficulty.easy;
    }
  }
}