enum TaskStatus {
  active('Active'),
  completed('Completed');

  const TaskStatus(this.label);

  final String label;

  bool get isCompleted => this == TaskStatus.completed;

  static TaskStatus fromString(String value) {
    return switch (value.toLowerCase()) {
      'completed' => TaskStatus.completed,
      _ => TaskStatus.active,
    };
  }
}
