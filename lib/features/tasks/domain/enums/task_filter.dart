enum TaskFilter {
  all('All'),
  upcoming('Upcoming'),
  completed('Completed');

  const TaskFilter(this.label);

  final String label;
}
