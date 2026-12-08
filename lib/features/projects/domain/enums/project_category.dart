enum ProjectCategory {
  product('Product'),
  client('Client'),
  internal('Internal');

  const ProjectCategory(this.label);

  final String label;

  static ProjectCategory fromString(String value) {
    return switch (value.toLowerCase()) {
      'client' => ProjectCategory.client,
      'internal' => ProjectCategory.internal,
      _ => ProjectCategory.product,
    };
  }
}
