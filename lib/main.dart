import 'package:flutter/material.dart';
import 'models/character_model.dart';
import 'models/task_model.dart';
import 'quest_map_screen.dart';
import 'services/sqlite_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SqliteService.initialize();
  runApp(const LifeQuestApp());
}

class LifeQuestApp extends StatefulWidget {
  const LifeQuestApp({super.key});

  @override
  State<LifeQuestApp> createState() => _LifeQuestAppState();
}

class _LifeQuestAppState extends State<LifeQuestApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData.light().copyWith(
        scaffoldBackgroundColor: const Color(0xFFF2F2F2),
        primaryColor: Colors.amber,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF5F5F5),
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.black87),
          titleTextStyle: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 22,
            fontFamily: 'Courier',
          ),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Color(0xFFF5F5F5),
          selectedItemColor: Colors.amber,
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
        ),
        cardColor: Colors.white,
        textTheme: ThemeData.light().textTheme.apply(
              bodyColor: Colors.black87,
              displayColor: Colors.black87,
            ),
      ),
      darkTheme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF121212),
        primaryColor: Colors.amber,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1A1A1A),
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.white),
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 22,
            fontFamily: 'Courier',
          ),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Color(0xFF1A1A1A),
          selectedItemColor: Colors.amber,
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
        ),
        cardColor: const Color(0xFF2C2C2C),
      ),
      home: MainNavigationScreen(
        themeMode: _themeMode,
        onThemeToggle: _toggleTheme,
      ),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  final ThemeMode themeMode;
  final VoidCallback onThemeToggle;

  const MainNavigationScreen({
    super.key,
    required this.themeMode,
    required this.onThemeToggle,
  });

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;
  Character? _character;
  List<Task> _tasks = [];
  bool _isLoading = true;
  final SqliteService _db = SqliteService();

  @override
  void initState() {
    super.initState();
    _loadAppData();
  }

  Future<void> _loadAppData() async {
    final savedCharacter = await _db.loadCharacter();
    final savedTasks = await _db.loadTasks();

    if (savedCharacter != null) {
      _character = savedCharacter;
    } else {
      _character = _defaultCharacter();
      await _db.saveCharacter(_character!);
    }

    if (savedTasks.isNotEmpty) {
      _tasks = savedTasks;
    } else {
      _tasks = _defaultTasks();
      for (final task in _tasks) {
        await _db.saveTask(task);
      }
    }

    setState(() {
      _isLoading = false;
    });
  }

  Character _defaultCharacter() {
    return Character(
      id: '1',
      name: 'Aris',
      characterClass: 'Savaşçı',
      level: 5,
      currentXp: 600,
      maxXp: 1000,
      hp: 7,
      maxHp: 10,
      gold: 0,
      avatarAsset: 'knight',
      createdAt: DateTime.now(),
    );
  }

  List<Task> _defaultTasks() {
    return [
      Task(
        id: '1',
        title: 'Kitap Oku',
        description: '20 dk boyunca hedeflenen bölümünü oku ve notlarını çıkar.',
        difficulty: TaskDifficulty.easy,
        iconAsset: 'book_icon',
        location: 'Kütüphane',
        duration: '20 dk',
        createdAt: DateTime.now(),
      ),
      Task(
        id: '2',
        title: 'Push-up Seansı',
        description: '40 tekrar içinde üç set yap ve kondisyonunu güçlendir.',
        difficulty: TaskDifficulty.medium,
        iconAsset: 'sword_icon',
        location: 'Egzersiz Alanı',
        duration: '30 dk',
        createdAt: DateTime.now(),
      ),
      Task(
        id: '3',
        title: 'Vize Raporu',
        description: 'Raporu tamamla, son kontrolleri yap ve teslim et.',
        difficulty: TaskDifficulty.hard,
        iconAsset: 'scroll_icon',
        location: 'Ofis',
        duration: '2 saat',
        createdAt: DateTime.now(),
      ),
    ];
  }

  Future<void> _completeTask(Task task) async {
    await _db.completeTask(task.id);
    await _db.updateCharacterXp(_character!.id, task.xpReward);
    setState(() {
      final index = _tasks.indexWhere((t) => t.id == task.id);
      if (index != -1) {
        _tasks[index] = Task(
          id: task.id,
          title: task.title,
          description: task.description,
          difficulty: task.difficulty,
          iconAsset: task.iconAsset,
          location: task.location,
          duration: task.duration,
          isCompleted: true,
          createdAt: task.createdAt,
        );
        _character = Character(
          id: _character!.id,
          name: _character!.name,
          characterClass: _character!.characterClass,
          level: _character!.level,
          currentXp: _character!.currentXp + task.xpReward,
          maxXp: _character!.maxXp,
          hp: _character!.hp,
          maxHp: _character!.maxHp,
          gold: _character!.gold,
          avatarAsset: _character!.avatarAsset,
          createdAt: _character!.createdAt,
        );
      }
    });
  }

  void _showTaskDetails(BuildContext context, Task task) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    task.title,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
                    decoration: BoxDecoration(
                      color: _getDifficultyColor(task.difficulty).withAlpha(38),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      task.difficulty.displayName,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _getDifficultyColor(task.difficulty),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                task.description,
                style: TextStyle(
                  fontSize: 16,
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  _DetailChip(
                    icon: Icons.location_on,
                    label: task.location,
                    color: Colors.blueGrey,
                  ),
                  const SizedBox(width: 10),
                  _DetailChip(
                    icon: Icons.timer,
                    label: task.duration,
                    color: Colors.amber,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ödül XP',
                        style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context).textTheme.bodySmall?.color,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '+${task.xpReward} XP',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Colors.amber,
                        ),
                      ),
                    ],
                  ),
                  task.isCompleted
                      ? Container(
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.green.withAlpha(38),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.check_circle, color: Colors.green),
                              SizedBox(width: 8),
                              Text('Tamamlandı', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        )
                      : ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber,
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                          ),
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('Görevi Tamamla'),
                          onPressed: () {
                            Navigator.pop(context);
                            _completeTask(task);
                          },
                        ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Color _getDifficultyColor(TaskDifficulty difficulty) {
    switch (difficulty) {
      case TaskDifficulty.easy:
        return Colors.green;
      case TaskDifficulty.medium:
        return Colors.orange;
      case TaskDifficulty.hard:
        return Colors.red;
    }
  }

  IconData _getTaskIcon(TaskDifficulty difficulty) {
    switch (difficulty) {
      case TaskDifficulty.easy:
        return Icons.menu_book;
      case TaskDifficulty.medium:
        return Icons.security;
      case TaskDifficulty.hard:
        return Icons.description;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('LifeQuest RPG'),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final screens = [
      TasksScreen(
        tasks: _tasks,
        onTaskTap: _showTaskDetails,
        getTaskIcon: _getTaskIcon,
        getDifficultyColor: _getDifficultyColor,
      ),
      const QuestMapScreen(),
      ProfileScreen(
        character: _character!,
        completedTasks: _tasks.where((t) => t.isCompleted).length,
      ),
      SettingsScreen(
        themeMode: widget.themeMode,
        onToggleTheme: widget.onThemeToggle,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('LifeQuest RPG'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              setState(() {
                _selectedIndex = 2;
              });
            },
          ),
        ],
      ),
      body: screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.task_alt),
            label: 'Görevler',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Harita',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Ayarlar',
          ),
        ],
      ),
    );
  }
}

class TasksScreen extends StatelessWidget {
  final List<Task> tasks;
  final void Function(BuildContext, Task) onTaskTap;
  final IconData Function(TaskDifficulty) getTaskIcon;
  final Color Function(TaskDifficulty) getDifficultyColor;

  const TasksScreen({
    super.key,
    required this.tasks,
    required this.onTaskTap,
    required this.getTaskIcon,
    required this.getDifficultyColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Günlük Görevler',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
                return TaskTile(
                  task: task,
                  index: index + 1,
                  icon: getTaskIcon(task.difficulty),
                  difficultyColor: getDifficultyColor(task.difficulty),
                  onTap: () => onTaskTap(context, task),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class TaskTile extends StatelessWidget {
  final Task task;
  final int index;
  final IconData icon;
  final Color difficultyColor;
  final VoidCallback onTap;

  const TaskTile({
    super.key,
    required this.task,
    required this.index,
    required this.icon,
    required this.difficultyColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = task.isCompleted
        ? Colors.green.withAlpha(31)
        : difficultyColor.withAlpha(31);

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Card(
        color: Theme.of(context).cardColor,
        margin: const EdgeInsets.only(bottom: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$index',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 6),
                    task.isCompleted
                        ? const Icon(Icons.check_circle, color: Colors.green, size: 20)
                        : Icon(icon, color: difficultyColor, size: 20),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                        color: task.isCompleted ? Colors.grey : null,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${task.location} • ${task.duration}',
                      style: TextStyle(fontSize: 13, color: Colors.grey[500]),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      task.isCompleted ? 'Tamamlandı ✓' : task.difficulty.displayName,
                      style: TextStyle(
                        fontSize: 13,
                        color: task.isCompleted ? Colors.green : difficultyColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '+${task.xpReward}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: task.isCompleted ? Colors.grey : Colors.amber,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'XP',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  final Character character;
  final int completedTasks;

  const ProfileScreen({
    super.key,
    required this.character,
    required this.completedTasks,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: Colors.amber.withAlpha(64),
                  child: const Icon(Icons.person_outline, size: 38, color: Colors.amber),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        character.name,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        character.characterClass,
                        style: TextStyle(
                          fontSize: 14,
                          color: theme.textTheme.bodyMedium?.color?.withAlpha(179),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _MiniStatChip(
                            label: 'Seviye',
                            value: character.level.toString(),
                            icon: Icons.star,
                            backgroundColor: Colors.amber.withAlpha(38),
                          ),
                          const SizedBox(width: 10),
                          _MiniStatChip(
                            label: 'Altın',
                            value: character.gold.toString(),
                            icon: Icons.monetization_on,
                            backgroundColor: Colors.amber.withAlpha(38),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Genel İlerleme',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 14),
                Text(
                  'XP: ${character.currentXp}/${character.maxXp}',
                  style: TextStyle(
                    color: theme.textTheme.bodyMedium?.color?.withAlpha(204),
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: character.xpProgress,
                    minHeight: 12,
                    backgroundColor: theme.dividerColor,
                    valueColor: const AlwaysStoppedAnimation(Colors.amber),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _ProfileStatCard(
                        title: 'Sağlık',
                        value: '${character.hp}/${character.maxHp}',
                        icon: Icons.favorite,
                        color: Colors.red,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ProfileStatCard(
                        title: 'Tamamlanan',
                        value: completedTasks.toString(),
                        icon: Icons.check_circle,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Başarılar',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 14),
                _AchievementTile(
                  title: 'Görev Şampiyonu',
                  description: '3 zorlu görevi tamamla',
                  icon: Icons.emoji_events,
                  color: Colors.amber,
                ),
                const SizedBox(height: 10),
                _AchievementTile(
                  title: 'Zirve Okur',
                  description: 'Kütüphane görevlerini bitir',
                  icon: Icons.book,
                  color: Colors.green,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.shield),
            label: const Text('Ekipmanımı Düzenle'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber,
              foregroundColor: Colors.black,
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;

  const SettingsScreen({
    super.key,
    required this.themeMode,
    required this.onToggleTheme,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = themeMode == ThemeMode.dark;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ayarlar',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          Card(
            color: Theme.of(context).cardColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 18),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.amber.withAlpha(41),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      isDark ? Icons.nightlight_round : Icons.wb_sunny,
                      color: Colors.amber,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tema Değiştirici',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isDark ? 'Karanlık temaya geçildi.' : 'Aydınlık temaya geçildi.',
                          style: TextStyle(
                            fontSize: 14,
                            color: Theme.of(context).textTheme.bodyMedium?.color?.withAlpha(179),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: onToggleTheme,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Text(isDark ? 'Aydınlık Tema' : 'Karanlık Tema'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Card(
            color: Theme.of(context).cardColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Oyun Deneyimi',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  const Text('Tema değişimi, profil ayarları ve görev hatırlatıcıları yakında ekleniyor.'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _DetailChip({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: color.withAlpha(36),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color)),
        ],
      ),
    );
  }
}

class _MiniStatChip extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color backgroundColor;

  const _MiniStatChip({
    required this.label,
    required this.value,
    required this.icon,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.amber),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProfileStatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _ProfileStatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withAlpha(38),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 14, color: Colors.grey)),
              const SizedBox(height: 6),
              Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }
}

class _AchievementTile extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color color;

  const _AchievementTile({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color.withAlpha(41),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodyMedium?.color?.withAlpha(179),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}