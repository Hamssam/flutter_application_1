enum TaskDifficulty {
  easy,
  medium,
  hard;

  String get displayName {
    switch (this) {
      case TaskDifficulty.easy:
        return 'Easy';
      case TaskDifficulty.medium:
        return 'Medium';
      case TaskDifficulty.hard:
        return 'Hard';
    }
  }

  int get xpReward {
    switch (this) {
      case TaskDifficulty.easy:
        return 50;
      case TaskDifficulty.medium:
        return 120;
      case TaskDifficulty.hard:
        return 500;
    }
  }
}

class Task {
  final String id;
  final String title;
  final String description;
  final TaskDifficulty difficulty;
  final String iconAsset;
  final String location;
  final String duration;
  final bool isCompleted;
  final DateTime createdAt;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.difficulty,
    required this.iconAsset,
    required this.location,
    required this.duration,
    this.isCompleted = false,
    required this.createdAt,
  });

  int get xpReward => difficulty.xpReward;

  Task copyWith({
    String? id,
    String? title,
    String? description,
    TaskDifficulty? difficulty,
    String? iconAsset,
    String? location,
    String? duration,
    bool? isCompleted,
    DateTime? createdAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      difficulty: difficulty ?? this.difficulty,
      iconAsset: iconAsset ?? this.iconAsset,
      location: location ?? this.location,
      duration: duration ?? this.duration,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
