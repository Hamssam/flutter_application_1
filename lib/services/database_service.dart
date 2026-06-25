import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/character_model.dart';
import '../models/task_model.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('lifequest.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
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
        avatarAsset TEXT NOT NULL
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
        isCompleted INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  // CHARACTER METHODS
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
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Character?> getCharacter() async {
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
      createdAt: DateTime.now(),
    );
  }

  // TASK METHODS
  Future<void> saveTask(Task task) async {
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
        'isCompleted': task.isCompleted ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Task>> getTasks() async {
    final db = await database;
    final maps = await db.query('tasks');
    return maps.map((map) => Task(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String,
      difficulty: TaskDifficulty.values.firstWhere(
        (e) => e.name == map['difficulty'],
      ),
      iconAsset: map['iconAsset'] as String,
      location: map['location'] as String,
      duration: map['duration'] as String,
      isCompleted: (map['isCompleted'] as int) == 1,
      createdAt: DateTime.now(),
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

  Future<void> close() async {
    final db = await database;
    db.close();
  }
}
