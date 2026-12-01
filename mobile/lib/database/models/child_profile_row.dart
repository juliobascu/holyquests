/// Fila de perfil hijo en SQLite.

class ChildProfileRow {

  const ChildProfileRow({

    required this.id,

    required this.name,

    required this.pinHash,

    required this.avatarEmoji,

    required this.level,

    required this.currentXp,

    required this.coins,

    required this.streak,

    required this.lastActivityDate,

    required this.streakShields,

    required this.streakShieldWeek,

    required this.createdAt,

    required this.isActive,

  });



  final String id;

  final String name;

  final String pinHash;

  final String avatarEmoji;

  final int level;

  final int currentXp;

  final int coins;

  final int streak;

  final String? lastActivityDate;

  final int streakShields;

  final String? streakShieldWeek;

  final DateTime createdAt;

  final bool isActive;



  factory ChildProfileRow.fromMap(Map<String, Object?> map) {

    return ChildProfileRow(

      id: map['id']! as String,

      name: map['name']! as String,

      pinHash: map['pin_hash']! as String,

      avatarEmoji: map['avatar_emoji']! as String,

      level: map['level']! as int,

      currentXp: map['current_xp']! as int,

      coins: map['coins']! as int,

      streak: map['streak']! as int,

      lastActivityDate: map['last_activity_date'] as String?,

      streakShields: map['streak_shields'] as int? ?? 1,

      streakShieldWeek: map['streak_shield_week'] as String?,

      createdAt: DateTime.parse(map['created_at']! as String),

      isActive: (map['is_active']! as int) == 1,

    );

  }



  Map<String, Object?> toInsertMap() => {

        'id': id,

        'name': name,

        'pin_hash': pinHash,

        'avatar_emoji': avatarEmoji,

        'level': level,

        'current_xp': currentXp,

        'coins': coins,

        'streak': streak,

        'last_activity_date': lastActivityDate,

        'streak_shields': streakShields,

        'streak_shield_week': streakShieldWeek,

        'created_at': createdAt.toIso8601String(),

        'is_active': isActive ? 1 : 0,

      };

}


