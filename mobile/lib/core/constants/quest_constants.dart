/// Tipos y categorías de Quest para el MVP.
abstract final class QuestConstants {
  static const categories = [
    ('spiritual', '📖', 0xFF6B4E9B),
    ('service', '🤝', 0xFF4CAF7A),
    ('family', '🏠', 0xFFD4A853),
    ('health', '💪', 0xFFE05A5A),
    ('study', '📚', 0xFF5B8DEF),
    ('responsibility', '⚔️', 0xFF8B6BB8),
  ];

  static const statuses = [
    'pending',
    'accepted',
    'in_review',
    'approved',
    'rejected',
  ];
}

enum QuestAssignmentStatus {
  pending,
  accepted,
  inReview,
  approved,
  rejected;

  String get code => switch (this) {
        QuestAssignmentStatus.pending => 'pending',
        QuestAssignmentStatus.accepted => 'accepted',
        QuestAssignmentStatus.inReview => 'in_review',
        QuestAssignmentStatus.approved => 'approved',
        QuestAssignmentStatus.rejected => 'rejected',
      };

  static QuestAssignmentStatus fromCode(String code) => switch (code) {
        'pending' => QuestAssignmentStatus.pending,
        'accepted' => QuestAssignmentStatus.accepted,
        'in_review' => QuestAssignmentStatus.inReview,
        'approved' => QuestAssignmentStatus.approved,
        'rejected' => QuestAssignmentStatus.rejected,
        _ => QuestAssignmentStatus.pending,
      };
}
