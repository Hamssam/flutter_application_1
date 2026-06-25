class Character {
  final String id;
  final String name;
  final String characterClass; // e.g., "Warrior", "Mage", "Rogue"
  final int level;
  final int currentXp;
  final int maxXp;
  final int hp;
  final int maxHp;
  final int gold;
  final String avatarAsset;
  final DateTime createdAt;

  Character({
    required this.id,
    required this.name,
    required this.characterClass,
    required this.level,
    required this.currentXp,
    required this.maxXp,
    required this.hp,
    required this.maxHp,
    required this.gold,
    required this.avatarAsset,
    required this.createdAt,
  });

  double get xpProgress => currentXp / maxXp;
  double get hpProgress => hp / maxHp;

  Character copyWith({
    String? id,
    String? name,
    String? characterClass,
    int? level,
    int? currentXp,
    int? maxXp,
    int? hp,
    int? maxHp,
    int? gold,
    String? avatarAsset,
    DateTime? createdAt,
  }) {
    return Character(
      id: id ?? this.id,
      name: name ?? this.name,
      characterClass: characterClass ?? this.characterClass,
      level: level ?? this.level,
      currentXp: currentXp ?? this.currentXp,
      maxXp: maxXp ?? this.maxXp,
      hp: hp ?? this.hp,
      maxHp: maxHp ?? this.maxHp,
      gold: gold ?? this.gold,
      avatarAsset: avatarAsset ?? this.avatarAsset,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
