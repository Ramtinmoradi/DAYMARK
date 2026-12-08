enum TaskPriority {
  low('Low', 2),
  medium('Medium', 1),
  high('High', 0);

  const TaskPriority(this.label, this.sortRank);

  final String label;
  final int sortRank;

  static TaskPriority fromString(String value) {
    return switch (value.toLowerCase()) {
      'high' => TaskPriority.high,
      'medium' => TaskPriority.medium,
      _ => TaskPriority.low,
    };
  }
}
