enum Role {
  driver('Conductor'),
  supervisor('Supervisor');

  const Role(this.label);
  final String label;
  Role get other => this == driver ? supervisor : driver;
}
